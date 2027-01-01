var $ink; $paper; $accent : Integer
$ink:=0x183B3C
$paper:=0xF5F2E9
$accent:=0x163F42
If (Form.settings.dark)
	$ink:=0xE4EDE8
	$paper:=0x202B32
End if
If (Form.settings.copper)
	$accent:=0x804329
End if
OBJECT SET RGB COLORS(*; "paper"; $paper; $paper)
OBJECT SET RGB COLORS(*; "mast"; $accent; $accent)
var $name : Text
For each ($name; ["heading"; "identity"; "journal"; "feedback"; "summary"; "actor"; "term"])
	OBJECT SET RGB COLORS(*; $name; $ink; $paper)
End for each
