## Based on workshop on WeMakeDevs with Kunal and Tony

`pre-commit` hook script

Place in .git/hooks folder

```
#!/bin/bash

# The working directory is the root of the repository
bash ./review-agent.sh HEAD
```

Make sure it's executable:
`chmod 755 .git/hooks/pre-commit`

Then of course Cline CLI must be installed:
`npm i cline -g`

I find it was best to use Node v22 on an ARM64 Mac, not Node v24.

Once Cline is configured with an auth token, you can run the review script:
`bash ./review-agent.sh HEAD security` -- Run a security review.

Of course, it's possible to use Cline with Openrouter free models as Cline CLI is open sourced.

