# Make sure you're on Ubuntu (native), Docker is running, and Module 1 is complete.
kubectl config current-context     # should be k3d-gitops-local
kubectl get ns flux-system         # should exist

# Local variables to reuse (edit for your account)
export GH_USER="RougeLeader120378"
export REPO="ai-gitops-course"

# Pull latest repo
cd ~
test -d "$REPO" || git clone "https://github.com/$GH_USER/$REPO.git"
cd "$REPO"
git pull

