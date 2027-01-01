var $doc : cs.IssueEntity
var $out : Collection
$out:=[]
Try
	For each ($doc; ds.Issue.query("ID <= 3"))
		$out.push(cs.Registry.new().pdf($doc; Folder("/PACKAGE/site/public")))
	End for each
Catch
	$out.push(Last errors)
End try
File("/PACKAGE/.probe/print.json").setText(JSON Stringify($out))
QUIT 4D
