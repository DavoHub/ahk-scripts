Commands := [
    ,{trigger: 1, output: 1}
    ,{trigger: 2, output: 2}
    ,{trigger: 3, output: 3}
    ,{trigger: "q", output: 4}
    ,{trigger: "w", output: 5}
    ,{trigger: "e", output: 6}
    ,{trigger: "t", output: 7}]

Execution(output)
{
    Send, %output%
    MouseClick, left
    return
}

For index, command in Commands {
    boundfunc := Func("Execution").Bind(command.output)
    Hotkey, % "$" command.trigger, %boundfunc%
}