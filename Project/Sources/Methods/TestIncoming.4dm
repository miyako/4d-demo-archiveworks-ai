#DECLARE($tests : Object)
var $c : cs.Care
var $p : Object
var $cmd; $err : Text
var $id : Integer
$c:=cs.Care.new()
ds.startTransaction()
$p:=Defaults("Request")
$p.direction:="Incoming"
$tests.rejectLocalIncoming:=($c.run("Request"; 3; "Registrar"; $p)#"")
$p:=Defaults("Register")
$p.title:="Incoming textile"
$p.accession:="IN-001"
$p.placeID:=5
$err:=$c.run("Register"; 0; "Registrar"; $p)
$id:=ds.Work.query("accession = 'IN-001'").first().ID
$tests.rejectOffsiteOutgoing:=($c.run("Request"; $id; "Registrar"; Defaults("Request"))#"")
For each ($cmd; ["Request"; "Evidence"; "Assess"; "Approve"; "Dispatch"; "Receive"])
	$p:=Defaults($cmd)
	If ($cmd="Request")
		$p.direction:="Incoming"
	End if
	If ($cmd="Dispatch")
		$p.placeID:=2
	End if
	$err:=$err+$c.run($cmd; $id; "Registrar"; $p)
End for each
$tests.incomingReceipt:=($err="") & (ds.Work.get($id).placeID=2)
$tests.incomingReturnGate:=($c.run("Return"; $id; "Registrar"; {})="Record a return assessment after receipt.")
$err:=$c.run("Assess"; $id; "Registrar"; Defaults("Assess"))
$err:=$err+$c.run("Return"; $id; "Registrar"; {})
$tests.incomingReturned:=($err="") & (ds.Work.get($id).placeID=5) & (ds.Relocation.query("workID = :1"; $id).length=2)
ds.cancelTransaction()
