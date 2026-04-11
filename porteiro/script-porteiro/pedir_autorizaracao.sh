#!/bin/bash
INSTANCE_ID_PORTEIRO=i-0554a98ad19420f07
PEM_PATH="/home/valmir/aws/desafio-marc-2026/desafio4/porteiro.pem"
SERVIDOR_RDS_1=banco.c4nckw8qytev.us-east-1.rds.amazonaws.com
PORTA_LOCAL_RDS_1=3307

# Verifica se o túnel já está ativo
if lsof -i :$PORTA_LOCAL_RDS_1 > /dev/null 2>&1; then
  echo "Túnel já está ativo na porta $PORTA_LOCAL_RDS_1. Encerrando."
  exit 1
fi

# Busca IP público da EC2
IP_PORTEIRO=$(aws ec2 describe-instances \
  --instance-ids $INSTANCE_ID_PORTEIRO \
  --region us-east-1 \
  --query "Reservations[0].Instances[0].PublicIpAddress" \
  --output text)

if [ -z "$IP_PORTEIRO" ] || [ "$IP_PORTEIRO" == "None" ]; then
  echo "Erro: não foi possível obter o IP da EC2. Verifique se a instância está rodando."
  exit 1
fi

echo "IP do porteiro: $IP_PORTEIRO"

# Cria o túnel SSH em background
ssh -f -N -i $PEM_PATH ec2-user@$IP_PORTEIRO \
  -L $PORTA_LOCAL_RDS_1:$SERVIDOR_RDS_1:3306

if [ $? -eq 0 ]; then
  echo "Porteiro liberou acesso para:"
  echo "> $SERVIDOR_RDS_1 no endereço 127.0.0.1:$PORTA_LOCAL_RDS_1"
else
  echo "Erro: falha ao estabelecer o túnel SSH."
  exit 1
fi
