#!/bin/bash

# Unpack the newest original feed into feed/, so that its changes can be seen in the Git history.

set -euo pipefail

FEED_FILE=$(ls "/tmp/$FEED_NAME/original/"*.zip | sort | tail -1)

# Files that are no longer in the original feed should not stay.
rm -f feed/*.txt
unzip -o "$FEED_FILE" -d feed/
