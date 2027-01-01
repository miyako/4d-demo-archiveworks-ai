Form.total0:=String(ds.Work.all().length)
Form.total1:=String(ds.Work.query("held = true").length)
Form.total2:=String(ds.Loan.query("stage # :1"; "Returned").length)
Form.total3:=String(ds.Exposure.all().work.length)
Form.rows:=ds.Work.browse(Form.term; Form.scope)
Form.summary:=Form.scope+"     /     "+String(Form.rows.length)+" objects"
Form.work:=Form.rows.first()
If (Form.work#Null)
	LISTBOX SELECT ROW(*; "results"; 1)
End if
InspectWork
