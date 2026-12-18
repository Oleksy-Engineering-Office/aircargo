# Two stations side by side: take-off, chat, and a file's flight.
# Record from the repo root (needs vhs + tmux, and `uv sync` done):  vhs demo/demo.tape
Output demo/demo.gif

Set Shell "bash"
Set FontSize 14
Set Width 1600
Set Height 800
Set Padding 8
Set Theme "Builtin Dark"
Set TypingSpeed 50ms

Hide
Type "export R=$PWD D=/tmp/aircargo-demo AIRCARGO_SECRET='correct horse battery staple'"
Enter
Type "rm -rf $D && mkdir -p $D/cargo && head -c 120000000 /dev/urandom > $D/cargo/flight-recorder.bin && cd $D/cargo && clear"
Enter
Sleep 1s
Type "tmux -L aircargo-demo -f /dev/null new -s demo '$R/.venv/bin/aircargo --name kestrel --port 47475 --downloads $D/kestrel --theme amber' \; set status off \; split-window -h '$R/.venv/bin/aircargo --name osprey --port 47476 --peer 127.0.0.1:47475 --downloads $D/osprey --theme green'"
Enter
Show

Sleep 5s

# osprey (right) says hello
Type "hello from osprey ✈"
Enter
Sleep 1.5s

# kestrel (left) answers and ships a file
Ctrl+B
Type "o"
Sleep 300ms
Type "roger — sending the flight recorder"
Enter
Sleep 1s
Type "/send flight-recorder.bin"
Enter
Sleep 8s

# land both stations (closes tmux)
Hide
Ctrl+Q
Sleep 1s
Ctrl+Q
Sleep 1s
