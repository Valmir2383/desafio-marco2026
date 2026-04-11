const { EC2Client, StartInstancesCommand, StopInstancesCommand } = require("@aws-sdk/client-ec2");
const { RDSClient, StartDBInstanceCommand, StopDBInstanceCommand } = require("@aws-sdk/client-rds");

const ec2 = new EC2Client({ region: "us-east-1" });
const rds = new RDSClient({ region: "us-east-1" });

const EC2_ID = "i-0554a98ad19420f07";
const RDS_ID = process.env.RDS_INSTANCE_ID;

const ignoreState = (err) => {
    if (err.name === "InvalidDBInstanceStateFault" || err.name === "IncorrectInstanceState") {
        console.warn("Recurso já está no estado desejado, ignorando:", err.message);
        return;
    }
    throw err;
};

exports.startEC2Instances = async () => {
    await ec2.send(new StartInstancesCommand({ InstanceIds: [EC2_ID] })).catch(ignoreState);
    console.log("Porteiro (EC2) ligado");

    await rds.send(new StartDBInstanceCommand({ DBInstanceIdentifier: RDS_ID })).catch(ignoreState);
    console.log("RDS ligado");

    return { statusCode: 200, body: "Porteiro e RDS ligados!" };
};

exports.stopEC2Instances = async () => {
    await ec2.send(new StopInstancesCommand({ InstanceIds: [EC2_ID] })).catch(ignoreState);
    console.log("Porteiro (EC2) desligado");

    await rds.send(new StopDBInstanceCommand({ DBInstanceIdentifier: RDS_ID })).catch(ignoreState);
    console.log("RDS desligado");

    return { statusCode: 200, body: "Porteiro e RDS desligados!" };
};
