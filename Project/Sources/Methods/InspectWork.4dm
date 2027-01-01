var $w : cs.WorkEntity
var $l : cs.LoanEntity
var $cr : Text
$cr:=Char(13)
$w:=Form.work
Form.heading:="No matching works"
Form.identity:=""
Form.journal:=""
Form.gate:="Clear search and choose Collection."
If ($w=Null)
	return
End if
Form.heading:=$w.title
Form.identity:=$w.accession+"     /     "+$w.creator+"     /     "+$w.materials+"   ·   "+$w.dimensions+$cr+$w.place.room+"   /   "+$w.place.cabinet+"   /   "+$w.place.shelf+"   /   "+$w.place.mount+"     ·     "+$w.handling+$cr+$w.provenance+"     ·     "+$w.rights+$cr+"Target   "+String($w.lowC)+"–"+String($w.highC)+" °C     /     "+String($w.lowRH)+"–"+String($w.highRH)+" % RH"
Form.gate:=$w.barrier()
If (Form.gate="")
	Form.gate:="Current condition · no hold"
End if
$l:=$w.loanFile()
If ($l#Null)
	Form.gate:=$l.stage+"    /    "+Form.gate
End if
Form.journal:=cs.Registry.new().lines($w; "History").join($cr)
