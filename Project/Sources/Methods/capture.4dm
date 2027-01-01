var $view; $err : Text
var $window; $unused : Integer
$unused:=Get database parameter(User param value; $view)
$err:=SeedMuseum
If ($err#"")
	File("/PACKAGE/.probe/error.txt").setText($err)
	QUIT 4D
	return
End if
$window:=Open form window("Desk"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Desk"; {capture: $view}; *)
CALL FORM($window; Formula(CaptureDesk))
