#!/bin/bash
# Script 2 - Sincronizar pasta local com S3
# Usuário: gustavo | Role: role-time-dev | Token temporário STS

set -e

PROFILE="awscli"
ROLE_ARN="arn:aws:iam::804826263064:role/role-time-dev"
REGION="us-east-1"
BUCKET="desafio1-labs2.0"
LOCAL_DIR="/home/valmir/aws/bia/desafio1-marco2026"
S3_PREFIX="desafio1-marco2026"

echo "==> [1/3] Obtendo token temporário via STS (role-time-dev)..."
CREDS=$(aws sts assume-role \
  --role-arn "$ROLE_ARN" \
  --role-session-name "sessao-s3-sync-bia" \
  --profile "$PROFILE" \
  --query "Credentials.[AccessKeyId,SecretAccessKey,SessionToken]" \
  --output text)

export AWS_ACCESS_KEY_ID=$(echo "$CREDS" | awk '{print $1}')
export AWS_SECRET_ACCESS_KEY=$(echo "$CREDS" | awk '{print $2}')
export AWS_SESSION_TOKEN=$(echo "$CREDS" | awk '{print $3}')
export AWS_DEFAULT_REGION="$REGION"

echo "    Token obtido. Expira em 1h."
echo "    Identidade assumida: $(aws sts get-caller-identity --query Arn --output text)"

echo ""
echo "==> [2/3] Sincronizando $LOCAL_DIR → s3://$BUCKET/$S3_PREFIX/"
aws s3 sync "$LOCAL_DIR" "s3://$BUCKET/$S3_PREFIX/" \
  --exclude "*.sh" \
  --exclude ".instance_id"

echo ""
echo "==> [3/3] Verificando arquivos no S3..."
aws s3 ls "s3://$BUCKET/$S3_PREFIX/" --recursive --human-readable

echo ""
echo "======================================"
echo " Sync concluído com sucesso!"
echo " Origem:  $LOCAL_DIR"
echo " Destino: s3://$BUCKET/$S3_PREFIX/"
echo " Região:  $REGION"
echo "======================================"
