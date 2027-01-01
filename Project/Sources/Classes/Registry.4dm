Function lines($w : cs.WorkEntity; $kind : Text) -> $rows : Collection
	var $l : cs.LoanEntity
	var $e : Object
	var $total : Real
	$rows:=[]
	$l:=$w.loanFile()
	If ($l#Null)
		$rows.push("LOAN    /    "+$l.direction+"   ·   "+$l.partner+"   ·   "+$l.stage)
		$rows.push($l.facility+"     /     USD "+String($l.insurance)+"     /     "+$l.courier)
		$rows.push("Pack    "+$l.packing)
	End if
	If ($kind="Packing")
		$rows.push("")
		$rows.push("CUSTODY   /   check before departure")
		$rows.push("[   ]   Confirm handling: "+$w.handling)
		$rows.push("[   ]   Verify mount: "+$w.place.mount+" · "+$w.place.room)
		$rows.push("[   ]   Record seal and case number ____________________")
		$rows.push("[   ]   Buffer "+String($w.lowRH)+"–"+String($w.highRH)+" % RH")
		$rows.push("[   ]   Monitor "+String($w.lowC)+"–"+String($w.highC)+" °C")
		$rows.push("Courier signature __________________   Date __________")
	End if
	$rows.push("CONDITION    /    "+String(ds.Assessment.query("workID = :1"; $w.ID).length)+" inspections")
	For each ($e; ds.Assessment.query("workID = :1 order by ID desc"; $w.ID))
		$rows.push($e.stamp+"   ·   "+$e.actor+"    /    "+String($e.severity)+" of 5")
		$rows.push($e.observation+"   →   "+$e.actionNeeded+"    "+($e.attachment || ""))
	End for each
	If ($kind#"Packing")
		For each ($e; ds.Treatment.query("workID = :1"; $w.ID))
			$total:=$total+Num($e.estimated)
			$rows.push("PLAN    "+$e.steps+"   /   "+$e.supplies+"   ·   "+$e.risk)
			$rows.push($e.actor+"    "+$e.stamp+"    USD "+String($e.estimated))
		End for each
		For each ($e; ds.Intervention.query("treatment.workID = :1 order by ID asc"; $w.ID))
			$rows.push($e.stage+"    "+$e.actor+"    "+$e.stamp)
			$rows.push($e.notes+"   "+($e.supplies || "")+"   "+($e.climate || ""))
		End for each
		$rows.push("Estimated care    /    USD "+String($total))
	End if
	If ($kind="History")
		For each ($e; ds.Relocation.query("workID = :1 order by ID desc"; $w.ID))
			$rows.push($e.stamp+"   "+$e.actor+"    "+$e.origin.room+" → "+$e.destination.room)
		End for each
		For each ($e; ds.Exposure.query("workID = :1"; $w.ID))
			$rows.push("ALERT   "+$e.reading.place.room+"   "+$e.reading.stamp)
			If ($e.reading.windowEnd>$e.reading.windowStart)
				$rows.push("Duration "+String($e.reading.windowEnd-$e.reading.windowStart)+" s, ended "+String(cs.Care.new().seconds($e.reading.stamp)-$e.reading.windowEnd)+" s before entry")
			End if
			$rows.push(String($e.reading.degrees)+" °C   "+String($e.reading.humidity)+"%   /   target "+$e.limits)
		End for each
		For each ($e; ds.LoanEvent.query("loan.workID = :1"; $w.ID))
			$rows.push($e.stage+"   "+$e.loan.partner+"   "+$e.actor+"    "+$e.stamp)
		End for each
	End if

Function issue($w : cs.WorkEntity; $kind : Text; $actor : Text) -> $doc : cs.IssueEntity
	var $rows : Collection
	If ((Trim($actor)="") | (($kind="Packing") & ($w.loanFile()=Null)) | (($kind="Condition") & ($w.latest()=Null)))
		return Null
	End if
	$rows:=[$w.accession+"    /    "+$w.title; $w.creator+"   ·   "+$w.materials+"   ·   "+$w.dimensions; $w.place.room+"   /   "+$w.place.cabinet+"   /   "+$w.place.shelf+"   /   "+$w.place.mount; $w.provenance+"   ·   "+$w.rights; $w.barrier(); ""]
	$doc:=ds.Issue.new()
	$doc.workID:=$w.ID
	$doc.category:=$kind
	$doc.actor:=$actor
	$doc.stamp:=Substring(String(Current date; ISO date); 1; 10)+" "+String(Current time)
	$doc.edition:=1+ds.Issue.query("workID = :1 and category = :2"; $w.ID; $kind).length
	var $row : Text
	For each ($row; This.lines($w; $kind))
		$rows.push($row)
	End for each
	$doc.snapshot:=JSON Stringify($rows)
	If (Not($doc.save().success))
		return Null
	End if

Function correct($id : Integer; $actor : Text; $note : Text) -> $doc : cs.IssueEntity
	var $original : cs.IssueEntity
	var $rows : Collection
	$original:=ds.Issue.get($id)
	If (($original=Null) | (Trim($actor)="") | (Trim($note)=""))
		return Null
	End if
	$doc:=ds.Issue.new()
	$doc.workID:=$original.workID
	$doc.category:=$original.category
	$doc.amendsID:=$id
	$doc.edition:=1+ds.Issue.query("workID = :1 and category = :2"; $doc.workID; $doc.category).length
	$doc.actor:=$actor
	$doc.stamp:=Substring(String(Current date; ISO date); 1; 10)+" "+String(Current time)
	$rows:=JSON Parse($original.snapshot)
	$rows.push("AMENDMENT TO AW "+String($id)+"   /   "+$actor+"   /   "+$doc.stamp)
	$rows.push(Trim($note))
	$doc.snapshot:=JSON Stringify($rows)
	If (Not($doc.save().success))
		return Null
	End if

Function pdf($doc : cs.IssueEntity; $folder : 4D.Folder) -> $msg : Text
	var $file : 4D.File
	var $height; $n; $cut : Integer
	var $lines : Collection
	var $line : Text
	$file:=$folder.file($doc.category+"-"+String($doc.ID)+".pdf")
	$lines:=[]
	For each ($line; JSON Parse($doc.snapshot))
		While (Length($line)>68)
			$cut:=68
			While (($cut>30) & (Substring($line; $cut; 1)#" "))
				$cut:=$cut-1
			End while
			$lines.push(Substring($line; 1; $cut))
			$line:=Substring($line; $cut+1)
		End while
		$lines.push($line)
	End for each
	SET PRINT OPTION(Destination option; 3; $file.platformPath)
	OPEN PRINTING JOB
	var $sheet : Object
	$sheet:={reportTitle: $doc.category+"   /   "+Split string($lines[0]; " ")[0]; ref: "AW "+String($doc.ID)+"    ·    Edition "+String($doc.edition)+"    /    "+$doc.stamp+"    /    "+$doc.actor}
	For ($n; 0; $lines.length-1; 24)
		If ($n>0)
			PAGE BREAK
		End if
		$sheet.body:=$lines.slice($n; $n+24).join(Char(13))
		$sheet.folio:="MERIDIAN    /    FIXED RECORD                                        "+String(1+($n\24))+"   /   "+String(1+(($lines.length-1)\24))
		$height:=Print form("Sheet"; $sheet; 0; 730)
	End for
	CLOSE PRINTING JOB
	$msg:="Print failed. Reprint issue "+String($doc.ID)
	If ($file.exists)
		$msg:="Documents   /   "+$file.name+".pdf"
	End if
