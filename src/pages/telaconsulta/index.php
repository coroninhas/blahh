<?php
require_once "../../data/connection.php";

$dados = null;
$contas = [];
$msg = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $id = $_POST["id"];

    try {
        // Força UTF-8 para evitar acentuação errada
        $conn->exec("SET NAMES utf8mb4");

        // Consulta cliente
        $stmt = $conn->prepare("SELECT * FROM Clientes WHERE id = ?");
        $stmt->execute([$id]);
        $dados = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($dados) {
            // Consulta contas do cliente
            $contasStmt = $conn->prepare("SELECT * FROM Contas WHERE cliente_id = ?");
            $contasStmt->execute([$id]);
            $contas = $contasStmt->fetchAll(PDO::FETCH_ASSOC);

            $dados["contas"] = $contas;
        } else {
            $msg = "Cliente não encontrado.";
        }

    } catch (PDOException $e) {
        $msg = "Erro ao consultar: " . $e->getMessage();
    }

} else {
    $msg = "Aguardando consulta...";
}
?>

<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <title>Consulta de Cliente</title>
    <link rel="stylesheet" href="estiloc.css">
</head>
<body>
<div class="container">
    <h1 class="inicial-header">Consultar Cliente</h1>

    <form method="post" class="consulta-form">
        <label for="id">ID do Cliente:</label>
        <input type="number" name="id" id="id" required>
        <button type="submit">Consultar</button>
    </form>

    <?php if (!empty($msg)) { ?>
        <p class="center"><b><?= htmlspecialchars($msg) ?></b></p>
    <?php } ?>

    <?php if ($dados) { ?>
        <div class="consulta-result">
            <h3>Dados do Cliente</h3>
            <p><b>ID:</b> <?= htmlspecialchars($dados['id']) ?></p>
            <p><b>Nome:</b> <?= htmlspecialchars($dados['nome']) ?></p>
            <p><b>Email:</b> <?= htmlspecialchars($dados['email']) ?></p>
            <p><b>Telefone:</b> <?= htmlspecialchars($dados['telefone']) ?></p>
            <p><b>Endereço:</b> <?= htmlspecialchars($dados['endereco']) ?></p>
            <p><b>Usuário:</b> <?= htmlspecialchars($dados['username']) ?></p>
            <p><b>Criado em:</b> <?= htmlspecialchars($dados['created_at']) ?></p>
            <p><b>Atualizado em:</b> <?= htmlspecialchars($dados['updated_at']) ?></p>

            <?php if (!empty($dados["contas"])) { ?>
                <h3>Contas</h3>
                <table border="1" cellpadding="6" cellspacing="0" style="margin:auto; color:#fff;">
                    <tr>
                        <th>ID</th>
                        <th>Tipo</th>
                        <th>Saldo</th>
                        <th>Limite</th>
                        <th>Status</th>
                    </tr>
                    <?php foreach ($dados["contas"] as $conta) { ?>
                        <tr>
                            <td><?= htmlspecialchars($conta["id"]) ?></td>
                            <td><?= htmlspecialchars($conta["tipo_conta"]) ?></td>
                            <td><?= htmlspecialchars($conta["saldo"]) ?></td>
                            <td><?= htmlspecialchars($conta["limite"]) ?></td>
                            <td><?= htmlspecialchars($conta["status"]) ?></td>
                        </tr>
                    <?php } ?>
                </table>
            <?php } else { ?>
                <p><i>Este cliente não possui contas cadastradas.</i></p>
            <?php } ?>
        </div>
    <?php } ?>

    <a href="../../index.php" class="inicial-menu">⬅ Voltar ao Menu</a>
</div>
</body>
</html>
