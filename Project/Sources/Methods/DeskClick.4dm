var $cmd; $key; $answer; $msg; $places : Text
var $id : Integer
var $p; $item : Object
var $loc : cs.PlaceEntity
var $issue : cs.IssueEntity
var $reg : cs.Registry
$cmd:=Form event.objectName
$reg:=cs.Registry.new()
If (Form.work#Null)
	$id:=Form.work.ID
End if
Case of
	: (["Collection"; "Holds"; "Loans"; "Exposure"; "Search"; "Recall"].includes($cmd))
		If ($cmd="Recall")
			Form.scope:=Form.settings.scope
			Form.term:=Form.settings.term
		Else
			If ($cmd#"Search")
				Form.scope:=$cmd
			End if
		End if
		DeskRefresh
		return
	: (["Theme"; "Accent"; "Save"].includes($cmd))
		Case of
			: ($cmd="Theme")
				Form.settings.dark:=Not(Form.settings.dark)
			: ($cmd="Accent")
				Form.settings.copper:=Not(Form.settings.copper)
			Else
				Form.settings.scope:=Form.scope
				Form.settings.term:=Form.term
		End case
		Form.pref.setText(JSON Stringify(Form.settings))
		DeskTheme
		Form.feedback:="Preferences saved. Recall view restores the saved filter and search."
		return
	: ($cmd="Guide")
		Form.scope:="Collection"
		Form.term:="MM-1001"
		DeskRefresh
		Form.journal:="THE TRAVELLING VESSEL"+Char(13)+"1    Try Approve. The recorded flaking glaze stops travel."+Char(13)+"2    Propose a repair, Authorise the plan, then Treat."+Char(13)+"3    Try Release. Work is not proof of condition."+Char(13)+"4    Assess again with severity 1 and a clear recommendation."+Char(13)+"5    Release under your name. Approve, then issue Condition."+Char(13)+"6    Dispatch to place 5. Receive, Assess on return and Return."
		Form.feedback:="MM-1001   /   Approve → Propose → Authorise → Treat → Assess → Release → Approve → Condition"
		return
	: ($cmd="Places")
		For each ($loc; ds.Place.all())
			$places:=$places+String($loc.ID)+"    "+$loc.room+" / "+$loc.cabinet+" / "+$loc.shelf+" / "+$loc.mount+"    ·    "+$loc.zone+Char(13)
		End for each
		ALERT($places)
		return
	: ($cmd="Weather")
		Form.feedback:=cs.Climate.new().forecast()
		return
	: ($cmd="Correct")
		$id:=Num(Request("Original report issue number"))
		If (OK=0)
			return
		End if
		$answer:=Request("Correction to append to issue "+String($id))
		If (OK=0)
			return
		End if
		$issue:=$reg.correct($id; Form.actor; $answer)
		If ($issue=Null)
			Form.feedback:="Check issue number, correction and responsible person."
		Else
			Form.feedback:=$reg.pdf($issue; Folder(fk documents folder))
		End if
		return
	: ($cmd="Reprint")
		$issue:=ds.Issue.get(Num(Request("Issue number")))
		If ($issue#Null)
			Form.feedback:=$reg.pdf($issue; Folder(fk documents folder))
		Else
			Form.feedback:="No such issue."
		End if
		return
	: (($id=0) & ($cmd#"Register"))
		Form.feedback:="Select a work."
		return
	: (["History"; "Condition"; "Packing"].includes($cmd))
		$issue:=$reg.issue(Form.work; $cmd; Form.actor)
		If ($issue=Null)
			Form.feedback:="Cannot issue: check person, condition and loan evidence."
		Else
			Form.feedback:=$reg.pdf($issue; Folder(fk documents folder))
		End if
		return
End case
$p:=Defaults($cmd)
If ($cmd="Request")
	If (Form.work.place.zone="Offsite")
		$p.direction:="Incoming"
		$p.partner:=Form.work.place.room
	End if
End if
If ($cmd="Dispatch")
	If (Form.work.place.zone="Offsite")
		$p.placeID:=2
	End if
End if
For each ($key; $p)
	$answer:=Request($cmd+"    /    "+$key; String($p[$key]))
	If (OK=0)
		return
	End if
	If (Value type($p[$key])=Is real)
		If (Not(Match regex("^-?[0-9]+([.][0-9]+)?$"; $answer)))
			Form.feedback:="Invalid number: "+$key
			return
		End if
		$p[$key]:=Num($answer)
	Else
		$p[$key]:=$answer
	End if
End for each
If (["Authorise"; "Release"; "Approve"; "Dispatch"; "Return"].includes($cmd))
	CONFIRM($cmd+" "+Form.work.accession+" as "+Form.actor+"?")
	If (OK=0)
		return
	End if
End if
$msg:=cs.Care.new().run($cmd; $id; Form.actor; $p)
If ($msg="")
	Form.feedback:=$cmd+" recorded.     /     "+Form.actor
	If ($cmd="Register")
		Form.scope:="Collection"
		Form.term:=$p.accession
	Else
		Form.term:=Form.work.accession
		Form.scope:="Collection"
	End if
	DeskRefresh
Else
	Form.feedback:=$msg
End if
