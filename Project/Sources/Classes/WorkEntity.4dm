Class extends Entity

Function latest() -> $a : cs.AssessmentEntity
	$a:=ds.Assessment.query("workID = :1 order by ID desc"; This.ID).first()

Function loanFile() -> $l : cs.LoanEntity
	$l:=ds.Loan.query("workID = :1 order by ID desc"; This.ID).first()

Function barrier() -> $reason : Text
	var $a : cs.AssessmentEntity
	$a:=This.latest()
	Case of
		: (This.held)
			$reason:="Conservation hold — complete treatment, reassess and release."
		: ($a=Null)
			$reason:="Condition assessment required."
		: ($a.examined<(Current date-90))
			$reason:="Assessment older than 90 days."
	End case

Function outside($c : Real; $rh : Real) -> $yes : Boolean
	$yes:=($c<This.lowC) | ($c>This.highC) | ($rh<This.lowRH) | ($rh>This.highRH)

Function occupied($place : Integer; $start : Real; $end : Real) -> $yes : Boolean
	// Rewind custody, intersecting each stay with [start, end).
	var $here : Integer
	var $until : Real
	var $move : cs.RelocationEntity
	$here:=This.placeID
	$until:=$end
	If (($start>=$end) | (This.registeredAt>=$end))
		return False
	End if
	For each ($move; ds.Relocation.query("workID = :1 and movedAt > :2 order by movedAt desc, ID desc"; This.ID; $start))
		If (($here=$place) & ($move.movedAt<$until))
			return True
		End if
		$here:=$move.originID
		If ($move.movedAt<$until)
			$until:=$move.movedAt
		End if
	End for each
	$yes:=($here=$place) & ($until>$start) & ($until>This.registeredAt)
