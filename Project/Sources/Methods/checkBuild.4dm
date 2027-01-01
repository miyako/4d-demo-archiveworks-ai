var $result : Object
$result:=Compile project()
LOG EVENT(Into 4D debug message; JSON Stringify($result))
File("/PACKAGE/build.json").setText(JSON Stringify($result; *))
QUIT 4D
