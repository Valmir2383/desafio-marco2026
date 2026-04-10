INSTANCE_ID_PORTEIRO=i-0554a98ad19420f07
IP_PORTEIRO=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID_PORTEIRO --query "Reservations[].Instances[].PublicIpAddress" --profile valmir --region us-east-1 --output json | grep -vE '\[|\]' | awk -F'"' '{ print $2 }')
echo $IP_PORTEIRO


exit 1
PEM_PATH=/home/valmir/aws/desafio-marc-2026/desafio4/porteiro.pem
SERVIDOR_RDS_1=banco.c4nckw8qytev.us-east-1.rds.amazonaws.com
PORTA_LOCAL_RDS_1=3307
SERVIDOR_RDS_2=banco.c4nckw8qytev.us-east-1.rds.amazonaws.com
PORTA_LOCAL_RDS_2=5433
ssh -f -N -i $PEM_PATH ec2-user@$IP_PORTEIRO -L $PORTA_LOCAL_RDS_1:$SERVIDOR_RDS_1:3306 -L $PORTA_LOCAL_RDS_2:$SERVIDOR_RDS_2:5432

echo "Porteiro liberou acesso para:"
echo "> $SERVIDOR_RDS_1 no endereço *127.0.0.1:$PORTA_LOCAL_RDS_1"
echo "> $SERVIDOR_RDS_2 no endereço *127.0.0.1:$PORTA_LOCAL_RDS_2"