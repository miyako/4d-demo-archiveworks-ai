var $w : cs.WorkEntity
var $err : Text
var $result : Object
Try
	$err:=SeedMuseum
	$w:=ds.Work.get(1)
	$result:={count: ds.Work.all().length; location: $w.place.room; loan: $w.loanFile().stage; issues: ds.Issue.all().length; held: $w.held; seedError: $err}
Catch
	$result:={exception: Last errors}
End try
File("/PACKAGE/evidence/restart.json").setText(JSON Stringify($result; *))
QUIT 4D
