#!/bin/bash
# Script 1 - Lançar instância EC2 bia-dev
# Usuário: gustavo | Role: role-time-dev | Token temporário STS

set -e

PROFILE="awscli"
ROLE_ARN="arn:aws:iam::804826263064:role/role-time-dev"
REGION="us-east-1"
INSTANCE_NAME="bia-dev"
AMI_ID="ami-05024c2628f651b80"       # Amazon Linux 2
INSTANCE_TYPE="t2.micro"
SUBNET_ID="subnet-00eb7a2a72e42db9d"
SG_ID="sg-04e3f8932923dc529"

echo "==> [1/3] Obtendo token temporário via STS (role-time-dev)..."
CREDS=$(aws sts assume-role \
  --role-arn "$ROLE_ARN" \
  --role-session-name "sessao-ec2-bia-dev" \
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
echo "==> [2/3] Lançando instância EC2 $INSTANCE_NAME..."
INSTANCE_ID=$(aws ec2 run-instances \
  --image-id "$AMI_ID" \
  --instance-type "$INSTANCE_TYPE" \
  --subnet-id "$SUBNET_ID" \
  --security-group-ids "$SG_ID" \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME},{Key=Projeto,Value=desafio1-marco2026}]" \
  --query "Instances[0].InstanceId" \
  --output text)

echo "    Instance ID: $INSTANCE_ID"

echo ""
echo "==> [3/3] Aguardando instância ficar running..."
aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"

STATE=$(aws ec2 describe-instances \
  --instance-ids "$INSTANCE_ID" \
  --query "Reservations[0].Instances[0].State.Name" \
  --output text)

PUBLIC_IP=$(aws ec2 describe-instances \
  --instance-ids "$INSTANCE_ID" \
  --query "Reservations[0].Instances[0].PublicIpAddress" \
  --output text)

echo ""
echo "======================================"
echo " EC2 lançada com sucesso!"
echo " Nome:       $INSTANCE_NAME"
echo " ID:         $INSTANCE_ID"
echo " Estado:     $STATE"
echo " IP Público: $PUBLIC_IP"
echo " Região:     $REGION"
echo "======================================"

# Salvar ID para uso no script de sync
echo "$INSTANCE_ID" > /home/valmir/aws/bia/desafio1-marco2026/.instance_id
