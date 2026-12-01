#!/usr/bin/env bash
# 一次性設定：讓 GitHub Actions 不用長期金鑰就能上傳到 Google Play。
# 用法：先 `gcloud auth login`，再執行 `bash scripts/setup-play-wif.sh <GCP 專案 ID>`。
# 可以重複執行；已經存在的資源會略過。
set -euo pipefail

PROJECT="${1:?用法：bash scripts/setup-play-wif.sh <GCP 專案 ID>}"
REPO="flyinglimao/lowbeam"
ENVIRONMENT="play"
SA_NAME="lowbeam-play"
POOL="github"
PROVIDER="lowbeam"
SA="$SA_NAME@$PROJECT.iam.gserviceaccount.com"
G=(--project "$PROJECT")

gcloud services enable androidpublisher.googleapis.com iam.googleapis.com \
  iamcredentials.googleapis.com sts.googleapis.com "${G[@]}"

gcloud iam service-accounts describe "$SA" "${G[@]}" >/dev/null 2>&1 \
  || gcloud iam service-accounts create "$SA_NAME" --display-name "Lowbeam Play upload" "${G[@]}"

gcloud iam workload-identity-pools describe "$POOL" --location global "${G[@]}" >/dev/null 2>&1 \
  || gcloud iam workload-identity-pools create "$POOL" --location global "${G[@]}"

# 只接受這個 repo、而且跑在 play environment（限定 main）的工作。
gcloud iam workload-identity-pools providers describe "$PROVIDER" \
  --workload-identity-pool "$POOL" --location global "${G[@]}" >/dev/null 2>&1 \
  || gcloud iam workload-identity-pools providers create-oidc "$PROVIDER" \
    --workload-identity-pool "$POOL" --location global "${G[@]}" \
    --issuer-uri "https://token.actions.githubusercontent.com" \
    --attribute-mapping "google.subject=assertion.sub,attribute.repository=assertion.repository" \
    --attribute-condition "assertion.repository=='$REPO' && assertion.environment=='$ENVIRONMENT'"

NUMBER="$(gcloud projects describe "$PROJECT" --format 'value(projectNumber)')"
POOL_PATH="projects/$NUMBER/locations/global/workloadIdentityPools/$POOL"

# 剛建立的服務帳號有時要等一下才查得到。
for attempt in 1 2 3 4 5; do
  gcloud iam service-accounts add-iam-policy-binding "$SA" "${G[@]}" \
    --role roles/iam.workloadIdentityUser \
    --member "principalSet://iam.googleapis.com/$POOL_PATH/attribute.repository/$REPO" \
    >/dev/null && break
  [ "$attempt" = 5 ] && exit 1
  sleep 10
done

gh variable set GCP_WIF_PROVIDER -R "$REPO" --body "$POOL_PATH/providers/$PROVIDER"
gh variable set PLAY_SERVICE_ACCOUNT -R "$REPO" --body "$SA"

printf '\n完成。接著到 Play Console「使用者和權限」邀請：\n  %s\n' "$SA"
