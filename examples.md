```bash
# Quick interaction. Very very fast by default.
# Only opinionation is:
# 1. You are in the shell
# 2. You are non-interactive
# 3. You must produce output only
cat data.json | ai "convert to yaml" | data.yaml

# Learn how to build commands.
ai "how to 'cat data.json > turn to yaml'"

# Build pipelines.
git diff | ai "summarise this diff" > summary.md

#
``` 

