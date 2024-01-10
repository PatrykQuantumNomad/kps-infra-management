# #!/bin/sh

if [ -f "$1" ]; then
  cat "$1" | jq -c .
else
  echo '{"message": "File not found"}'
fi
