var $window : Integer
var $error : Text
$error:=SeedMuseum
If ($error#"")
	ALERT($error)
	return
End if
$window:=Open form window("Desk"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Desk"; {}; *)
