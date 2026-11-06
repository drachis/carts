local console,started,crashed=printh
function printh(text)
 console(text,log_name,not started)
 started=true
end
function run_frame(work)
 if crashed then return end
 if not started then printh("started") end
 local finished,message=coresume(cocreate(work))
 if not finished then
  crashed=true
  printh("error: "..tostr(message))
 end
end
