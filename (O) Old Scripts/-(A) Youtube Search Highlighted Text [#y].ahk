;http://www.youtube.com/results?search_query=%s&page={startPage?}&utm_source=opensearch
;https://www.youtube.com/results?search_query=mario



#y::
{
 Send, ^c
 Sleep 50
 Run, https://www.youtube.com/results?search_query=%clipboard%
 Return
}