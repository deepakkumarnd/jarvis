#!/bin/bash
cd /Users/deepakkumar/Work/jarvis
rm -f tmp/pids/server.pid
exec /bin/zsh -lic 'cd /Users/deepakkumar/Work/jarvis && exec bin/dev'
