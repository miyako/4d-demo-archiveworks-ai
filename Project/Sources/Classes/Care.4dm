// A command returns an empty string only after every related save succeeds.
Function run($cmd : Text; $id : Integer; $actor : Text; $p : Object) -> $error : Text
	var $w : cs.WorkEntity
	var $stamp : Text
	If (Trim($actor)="")
		return "Name the responsible person."
	End if
	If (["Authorise"; "Release"].includes($cmd))
		var $officer : cs.OfficerEntity
		$officer:=ds.Officer.query("displayName = :1 and canRelease = true"; $actor).first()
		If (($officer=Null) || ($officer.displayName#$actor) || (Position("@"; $actor)>0))
			return "Only a designated conservation officer may sign this step."
		End if
	End if
	$stamp:=Substring(String(Current date; ISO date); 1; 10)+" "+String(Current time)
	ds.startTransaction()
	Try
		$w:=ds.Work.get($id)
		Case of
			: ($cmd="Register")
				$error:=This.register($p)
			: ($w=Null)
				$error:="Select an accession first."
			: ($cmd="Move")
				$error:=This.move($w; $p.placeID; $actor; $stamp; False)
			: ($cmd="Reading")
				$error:=This.measure($w.placeID; $p; $actor; $stamp)
			: (["Request"; "Evidence"; "Approve"; "Dispatch"; "Receive"; "Return"].includes($cmd))
				$error:=This.lending($cmd; $w; $p; $actor; $stamp)
			Else
				$error:=This.conserve($cmd; $w; $p; $actor; $stamp)
		End case
	Catch
		$error:=$cmd+" "+JSON Stringify(Last errors)
	End try
	If ($error="")
		ds.validateTransaction()
	Else
		ds.cancelTransaction()
	End if

Function put($e : Object) -> $error : Text
	var $result : Object
	$result:=$e.save()
	If (Not($result.success))
		$error:="Save refused: "+JSON Stringify($result)
	End if

Function register($p : Object) -> $error : Text
	var $w : cs.WorkEntity
	$p.accession:=Uppercase(Trim($p.accession))
	If (($p.accession="") | (Length($p.accession)>80) | (Trim($p.title)="") | (ds.Place.get($p.placeID)=Null))
		return "Provide accession, title and a valid place."
	End if
	If (ds.Work.query("accession = :1"; $p.accession).length>0)
		return "Duplicate accession."
	End if
	If (($p.lowRH<0) | ($p.highRH>100) | ($p.lowRH>=$p.highRH) | ($p.lowC>=$p.highC))
		return "Invalid environmental range."
	End if
	$w:=ds.Work.new()
	$w.fromObject($p)
	$w.registeredAt:=(Current date-!2000-01-01!)*86400+Num(Current time)
	$w.held:=False
	$error:=This.put($w)

Function move($w : cs.WorkEntity; $to : Integer; $actor : Text; $stamp : Text; $loan : Boolean) -> $error : Text
	var $dest : cs.PlaceEntity
	var $m : cs.RelocationEntity
	var $l : cs.LoanEntity
	$dest:=ds.Place.get($to)
	If (($dest=Null) | ($to=$w.placeID) | ($w.place=Null))
		return "Choose a different, valid destination."
	End if
	If ($w.held & (($dest.zone="Display") | ($dest.zone="Offsite")))
		return "Hold blocks display and outgoing movement."
	End if
	$l:=$w.loanFile()
	If (Not($loan))
		If (($dest.zone="Offsite") | ($w.place.zone="Offsite"))
			return "Use the loan desk for external custody."
		End if
		If ($l#Null)
			If (["Approved"; "Dispatched"; "Received"].includes($l.stage))
				return "Location reserved for loan."
			End if
		End if
	End if
	$m:=ds.Relocation.new()
	$m.fromObject({workID: $w.ID; originID: $w.placeID; destinationID: $to; actor: $actor; stamp: $stamp})
	$m.movedAt:=This.seconds($stamp)
	$error:=This.put($m)
	If ($error="")
		$w.placeID:=$to
		$error:=This.put($w)
	End if

Function seconds($stamp : Text) -> $value : Real
	$value:=(Date(Substring($stamp; 1; 10))-!2000-01-01!)*86400+Num(Time(Substring($stamp; 12)))

Function measure($place : Integer; $p : Object; $actor : Text; $stamp : Text) -> $error : Text
	var $r : cs.ReadingEntity
	var $x : cs.ExposureEntity
	var $w : cs.WorkEntity
	If (($p.degrees< -60) | ($p.degrees>80) | ($p.humidity<0) | ($p.humidity>100))
		return "Reading outside instrument range."
	End if
	var $duration; $delay : Real
	$duration:=$p.durationSeconds || 0
	$delay:=$p.endedSecondsAgo || 0
	If (($duration<0) | ($delay<0) | ($duration#Int($duration)) | ($delay#Int($delay)) | (($duration=0) & ($delay>0)))
		return "Use whole nonnegative seconds. Historical readings require a duration."
	End if
	$r:=ds.Reading.new()
	$r.fromObject({placeID: $place; actor: $actor; stamp: $stamp; degrees: $p.degrees; humidity: $p.humidity})
	$r.windowEnd:=This.seconds($stamp)-$delay
	$r.windowStart:=$r.windowEnd-$duration
	$error:=This.put($r)
	If ($error="")
		var $candidates : cs.WorkSelection
		$candidates:=ds.Work.query("placeID = :1"; $place)
		If ($duration>0)
			$candidates:=$candidates.or(ds.Relocation.query("originID = :1 and movedAt > :2"; $place; $r.windowStart).work)
		End if
		For each ($w; $candidates)
			If ($w.outside($p.degrees; $p.humidity) & (($duration=0) || $w.occupied($place; $r.windowStart; $r.windowEnd)))
				$x:=ds.Exposure.new()
				$x.fromObject({readingID: $r.ID; workID: $w.ID; limits: String($w.lowC)+"–"+String($w.highC)+" C / "+String($w.lowRH)+"–"+String($w.highRH)+" %"})
				$error:=This.put($x)
				If ($error#"")
					return $error
				End if
			End if
		End for each
	End if

Function conserve($cmd : Text; $w : cs.WorkEntity; $p : Object; $actor : Text; $stamp : Text) -> $error : Text
	var $a : cs.AssessmentEntity
	var $t : cs.TreatmentEntity
	var $i : cs.InterventionEntity
	var $stage : Text
	$a:=$w.latest()
	$t:=ds.Treatment.query("workID = :1 order by ID desc"; $w.ID).first()
	If ($t#Null)
		$stage:="Proposed"
		$i:=ds.Intervention.query("treatmentID = :1 and stage # :2 order by ID desc"; $t.ID; "Amend").first()
		If ($i#Null)
			$stage:=$i.stage
		End if
	End if
	Case of
		: ($cmd="Assess")
			If (($p.severity<1) | ($p.severity>5) | (Trim($p.observation)="") | (Trim($p.actionNeeded)=""))
				return "Record severity 1–5, observation and recommendation."
			End if
			$a:=ds.Assessment.new()
			$a.fromObject($p)
			$a.workID:=$w.ID
			$a.examined:=Current date
			$a.actor:=$actor
			$a.stamp:=$stamp
			$error:=This.put($a)
			If (($error="") & (($a.severity>=3) | (Position("stabili"; Lowercase($a.actionNeeded))>0)))
				$w.held:=True
				$error:=This.put($w)
			End if
			return $error
		: ($cmd="Propose")
			If (($a=Null) | (($stage#"") & ($stage#"Release")) | ($p.estimated<=0) | (Trim($p.steps)="") | (Trim($p.supplies)="") | (Trim($p.risk)=""))
				return "Need assessment, no open plan, steps, supplies, risks and positive estimate."
			End if
			$t:=ds.Treatment.new()
			$t.fromObject($p)
			$t.workID:=$w.ID
			$t.baselineID:=$a.ID
			$t.actor:=$actor
			$t.stamp:=$stamp
			$error:=This.put($t)
			If ($error="")
				$w.held:=True
				$error:=This.put($w)
			End if
			return $error
		: ($t=Null)
			return "Propose treatment first."
		: (($cmd="Authorise") & ($stage="Proposed"))
			$p.notes:="Plan authorised"
		: (($cmd="Treat") & ($stage="Authorise"))
			If ((Trim($p.notes)="") | (Trim($p.supplies)="") | (Trim($p.climate)=""))
				return "Describe intervention, supplies and climate."
			End if
		: (($cmd="Release") & ($stage="Treat"))
			If (($a.severity>=3) | (Position("stabili"; Lowercase($a.actionNeeded))>0) | ($a.examined<(Current date-90)) | ($a.ID<=$i.conditionRefID))
				return "New clear assessment required."
			End if
			$w.held:=False
			$error:=This.put($w)
			If ($error#"")
				return $error
			End if
			$p.notes:="Release on assessment "+String($a.ID)
		: (($cmd="Amend") & (Trim($p.notes || "")#""))
			// Append only; never replace the original.
		Else
			return "Invalid treatment sequence."
	End case
	$i:=ds.Intervention.new()
	$i.fromObject($p)
	$i.treatmentID:=$t.ID
	$i.conditionRefID:=$a.ID
	$i.stage:=$cmd
	$i.actor:=$actor
	$i.stamp:=$stamp
	$error:=This.put($i)

Function lending($cmd : Text; $w : cs.WorkEntity; $p : Object; $actor : Text; $stamp : Text) -> $error : Text
	var $l : cs.LoanEntity
	var $e : cs.LoanEventEntity
	var $a : cs.AssessmentEntity
	var $stage : Text
	$l:=$w.loanFile()
	$a:=$w.latest()
	If ($l#Null)
		$stage:=$l.stage
	End if
	Case of
		: (($cmd="Request") & (($stage="") | ($stage="Returned")))
			If ((Trim($p.partner)="") | (Not(["Incoming"; "Outgoing"].includes($p.direction))))
				return "Partner and direction required."
			End if
			If (($w.place.zone="Offsite")#($p.direction="Incoming"))
				return "Incoming loans start at the partner; outgoing loans start here."
			End if
			If (($p.direction="Incoming") & ($p.partner#$w.place.room))
				return "Partner must match the current off-site custodian."
			End if
			$l:=ds.Loan.new()
			$l.facility:=""
			$l.insurance:=0
			$l.courier:=""
			$l.packing:=""
			$l.workID:=$w.ID
			$l.homeID:=$w.placeID
			$l.partner:=$p.partner
			$l.direction:=$p.direction
			$l.stage:="Requested"
		: (($cmd="Evidence") & ($stage="Requested"))
			If (($p.insurance<=0) | (Trim($p.facility)="") | (Trim($p.courier)="") | (Trim($p.packing)=""))
				return "Supply approved facility reference, insurance, courier and packing."
			End if
			$l.insurance:=$p.insurance
			$l.facility:=$p.facility
			$l.courier:=$p.courier
			$l.packing:=$p.packing
		: ((($cmd="Approve") & ($stage="Requested")) | (($cmd="Dispatch") & ($stage="Approved")))
			$error:=$w.barrier()
			If ($error#"")
				return $error
			End if
			If (($l.insurance<=0) | ($l.facility="") | ($l.courier="") | ($l.packing=""))
				return "Missing facility approval, insurance or transport evidence."
			End if
			$l.stage:="Approved"
			$l.homeID:=$w.placeID
			If ($cmd="Dispatch")
				If (ds.Place.get($p.placeID)=Null)
					return "Unknown destination."
				End if
				If ((ds.Place.get($p.placeID).zone="Offsite")#($l.direction="Outgoing"))
					return "Destination incompatible with direction."
				End if
				If (($l.direction="Outgoing") & (ds.Place.get($p.placeID).room#$l.partner))
					return "Choose the named loan partner."
				End if
				$error:=This.move($w; $p.placeID; $actor; $stamp; True)
				$l.stage:="Dispatched"
			End if
		: (($cmd="Receive") & ($stage="Dispatched"))
			$l.stage:="Received"
		: (($cmd="Return") & ($stage="Received"))
			$e:=ds.LoanEvent.query("loanID = :1 order by ID desc"; $l.ID).first()
			If ($a.ID<=$e.assessmentNo)
				return "Record a return assessment after receipt."
			End if
			$error:=This.move($w; $l.homeID; $actor; $stamp; True)
			$l.stage:="Returned"
		Else
			return "Loan step already complete or out of order."
	End case
	If ($error="")
		$error:=This.put($l)
	End if
	If ($error="")
		$e:=ds.LoanEvent.new()
		$e.fromObject({loanID: $l.ID; stage: $cmd; actor: $actor; stamp: $stamp; notes: String($l.facility)+" / "+String($l.insurance)+" / "+String($l.courier)+" / "+String($l.packing)})
		If ($a#Null)
			$e.assessmentNo:=$a.ID
		End if
		$error:=This.put($e)
	End if
