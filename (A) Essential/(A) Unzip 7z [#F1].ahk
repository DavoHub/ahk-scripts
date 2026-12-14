#F1::sevenZip()

sevenZip()
{
  clipBck := Clipboard
  send {Ctrl Down}c{Ctrl Up}
  sleep 50
  files := Clipboard
  Clipboard := clipBck
  files := StrSplit(files, "`n", "`r")
  for k, file in files
  {
    outdir := getdir(file)
    if (A_Is64bitOS = true)
      run "C:\Program Files\7-Zip\7z.exe" x "%file%" -o"%outdir%" -y,, hide
    else
      run "C:\Program Files (x86)\7-Zip\7z.exe" x "%file%" -o"%outdir%" -y,, hide
  }
}

getdir(input)
{
  SplitPath, input,,parentdir,,filenoext
  final = %parentdir%\%filenoext%
  return final
}