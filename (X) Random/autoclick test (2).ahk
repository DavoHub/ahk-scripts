	SetKeyDelay -1
	SetMouseDelay -1
	SetBatchLines -1



toggle = 0
#MaxThreadsPerHotkey 2


~q & `::
Toggle := !Toggle
While Toggle {
click
    sleep, 1
}
return