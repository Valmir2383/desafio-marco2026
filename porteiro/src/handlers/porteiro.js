const { EC2Client, StartInstancesCommand, StopInstancesCommand } = require("@aws-sdk/client-ec2");

const client = new EC2Client({ region: "us-east-1" });
const params = {
    InstanceIds: ["i-0554a98ad19420f07"], // Seu ID do Porteiro
};

exports.startEC2Instances = async (event) => {
    try {
        const command = new StartInstancesCommand(params);
        const data = await client.send(command);
        console.log("Porteiro ligado com sucesso", data.StartingInstances);
        return { statusCode: 200, body: "Porteiro ligado!" };
    } catch (err) {
        console.error("Erro ao ligar o porteiro:", err);
        throw err;
    }
};

exports.stopEC2Instances = async (event) => {
    try {
        const command = new StopInstancesCommand(params);
        const data = await client.send(command);
        console.log("Porteiro desligado com sucesso", data.StoppingInstances);
        return { statusCode: 200, body: "Porteiro desligado!" };
    } catch (err) {
        console.error("Erro ao desligar o porteiro:", err);
        throw err;
    }
};