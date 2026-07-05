#!/bin/bash

COMMIT="${1:-HEAD}"
REVIEW_TYPE="${2:-general}"

case "$REVIEW_TYPE" in
  security)
    PROMPT="Review this code for: \
     1. Security issues only. \
     Provide specific, actionable feedback."
    ;;
  performance)
    PROMPT="Review this code for: \
     1. Performance issues and improvements only."
    ;;
  style)
    PROMPT="Review this code for: \
     1. Styling issues only."
    ;;
  *)
    PROMPT="Review this for: \
 1. Potential bugs \
 2. Security issues \
 3. Code quality improvements \
 4. Best practice violations."
    ;;
esac

if [ -z "$1" ]; then
  echo "Usage $0 <commit>"
  exit 1
fi

PROMPT="$PROMPT \n Provide specific, actionable feedback. DO NOT MAKE CHANGES TO ANY FILES. ONLY GIVE FEEDBACK"
echo $PROMPT
git show "$COMMIT" | cline -y "$PROMPT"

