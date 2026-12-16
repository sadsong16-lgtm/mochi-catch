Personal GitHub deployment environment for Rancher Desktop

The personal-github container keeps GitHub CLI authentication separate from the host's company account. Its home directory is stored in the Docker volume personal-github-home, and the project is mounted read-only at /source. Publishing happens from a separate clone in that volume.

Start from the project root:
  docker compose -f deploy/personal-github/compose.yaml up -d --build

Sign in to the personal account:
  docker exec -it personal-github gh auth login --hostname github.com --git-protocol https --web --scopes public_repo

Complete GitHub's device sign-in in a browser, then verify the account:
  docker exec personal-github gh auth status
  docker exec personal-github gh api user --jq .login
  docker exec personal-github gh auth setup-git

Set a personal Git author identity inside the isolated container once:
  docker exec -it personal-github git config --global user.name "YOUR NAME"
  docker exec -it personal-github git config --global user.email "YOUR PERSONAL EMAIL"

The deploy script copies the project files from the read-only /source mount into the isolated clone and pushes main. It does not read or write the host .git folder or use the host GitHub account. Run:
  docker exec -it personal-github /source/deploy/personal-github/deploy.sh

The deploy script verifies the sadsong16-lgtm account and expected repository before publishing. It creates a commit in the isolated deploy clone using the GitHub account's no-reply email.

Stop the container without deleting its saved personal login:
  docker compose -f deploy/personal-github/compose.yaml down

Do not use the -v option with down; it removes the isolated authentication volume.
