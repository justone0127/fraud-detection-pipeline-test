#!/bin/sh

set -e

NAMESPACE=$1
REPO_NAME=$2
MODEL_REGISTRY_NAME=$3
GITEA_USER=$4
#GITEA_ROUTE=$(oc get gitea gitea -n gitea -o jsonpath="{.status.giteaRoute}")
#GIT_URL=$GITEA_ROUTE/opentlc-mgr/$REPO_NAME.git
GITEA_ROUTE=https://$(oc get route gitea -n gitea -o jsonpath='{.spec.host}')
GIT_URL=$GITEA_ROUTE/$GITEA_USER/fraud-detection-pipeline
GIT_REVISION=$(git ls-remote "$GIT_URL" refs/heads/main | cut -f1)
DATASTORE_URL=$GITEA_ROUTE/$GITEA_USER/fraud-detection-pipeline/raw/branch/main/src/fraud-detection/card_transdata.csv
MODEL_REGISTRY_ENDPOINT=$(oc get route $MODEL_REGISTRY_NAME-https -n rhoai-model-registries -o jsonpath='{.spec.host}')

echo "GIT_URL: ${GIT_URL}"
echo "GIT_REVISION: ${GIT_REVISION}"
echo "DATASTORE_URL: ${DATASTORE_URL}"
echo "MODEL_REGISTRY_ENDPOINT: ${MODEL_REGISTRY_ENDPOINT}"

oc project ${NAMESPACE}

oc delete pipelinerun --all

env GIT_URL=${GIT_URL} \
    GIT_REVISION=${GIT_REVISION} \
    DATASTORE_URL=${DATASTORE_URL} \
    MODEL_REGISTRY_ENDPOINT=${MODEL_REGISTRY_ENDPOINT} \
    envsubst < yaml/tekton/pipeline-run.yaml.tmpl | oc create -n ${NAMESPACE} -f -

#sleep 10
#tkn pr logs -f -L
