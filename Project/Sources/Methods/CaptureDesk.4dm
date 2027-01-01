var $pic : Picture
var $file : 4D.File
FORM SCREENSHOT($pic)
$file:=File("/PACKAGE/site/public/"+Form.capture+".png")
$file.parent.create()
WRITE PICTURE FILE($file.platformPath; $pic)
ACCEPT
QUIT 4D
