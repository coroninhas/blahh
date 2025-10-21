<?php
require_once "../../data/connection.php";

$msg = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $tipo = $_POST['tipo'];
    $email = $_POST['email'];
    $usuario = $_POST['usuario'];
    $senha = $_POST['senha'];
    $telefone = $_POST['telefone'];
    $endereco = $_POST['endereco'];

    try {
        if ($tipo === "pf") {
            $nome = $_POST['nome'];
            $cpf = $_POST['cpf'];
            $data_nasc = $_POST['data_nasc'];

            // Chamada da procedure para pessoa física
            $stmt = $conn->prepare("CALL clientePF_cadastrar(?, ?, ?, ?, ?, ?, ?, ?)");
            $ok = $stmt->execute([
                $nome, $email, $telefone, $endereco,
                $usuario, $senha, $cpf, $data_nasc
            ]);
        } 
        elseif ($tipo === "pj") {
            $nome_fantasia = $_POST['nome_fantasia'];
            $razao_social = $_POST['razao_social'];
            $fundacao = $_POST['fundacao'];
            $cnpj = $_POST['cnpj'];

            // Chamada da procedure para pessoa jurídica
            $stmt = $conn->prepare("CALL clientePJ_Cadastrar(?, ?, ?, ?, ?, ?, ?, ?, ?)");
            $ok = $stmt->execute([
                $nome_fantasia, $email, $telefone, $endereco,
                $usuario, $senha, $cnpj, $razao_social, $fundacao
            ]);
        } 
        else {
            throw new Exception("Tipo de cliente inválido.");
        }

        if ($ok) {
            $msg = "Conta criada com sucesso!";
        } else {
            $msg = "Erro ao criar conta.";
        }

    } catch (PDOException $e) {
        $msg = "Erro no banco de dados: " . $e->getMessage();
    } catch (Exception $e) {
        $msg = "Erro: " . $e->getMessage();
    }

    // Fecha a conexão (PDO)
    $stmt = null;
    $conn = null;
}
?>

<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8" />
    <title>Criar Conta</title>
    <link rel="stylesheet" href="estilocr.css" />
    <script>
        function toggleFormFields() {
            const tipo = document.querySelector('select[name="tipo"]').value;
            const pfForm = document.getElementById('pf_form');
            const pjForm = document.getElementById('pj_form');
            const camposComuns = document.getElementById('campos_comuns');

            pfForm.style.display = "none";
            pjForm.style.display = "none";
            camposComuns.style.display = "none";

            if (tipo === "pf") {
                camposComuns.style.display = "block";
                pfForm.style.display = "block";
            } else if (tipo === "pj") {
                camposComuns.style.display = "block";
                pjForm.style.display = "block";
            }
        }

        window.addEventListener("DOMContentLoaded", () => {
            toggleFormFields();
            document.querySelector('select[name="tipo"]').addEventListener("change", toggleFormFields);
        });
    </script>
</head>
<body>
    <div class="container">
        <h1>Criar Conta</h1>

        <?php if (!empty($msg)) echo "<div class='mensagem-sucesso'><b>$msg</b></div>"; ?>

        <form method="post">
            <label>Tipo de Cliente:</label>
            <select name="tipo" required>
                <option value="">-- Selecione --</option>
                <option value="pf">Pessoa Física</option>
                <option value="pj">Pessoa Jurídica</option>
            </select><br><br>

            <div id="campos_comuns" style="display: none;">
                <label>Email:</label> <input type="email" name="email" required /><br />
                <label>Usuário:</label> <input type="text" name="usuario" required /><br />
                <label>Senha:</label> <input type="password" name="senha" required /><br />
                <label>Telefone:</label> <input type="text" name="telefone" /><br />
                <label>Endereço:</label> <input type="text" name="endereco" /><br /><br />
            </div>

            <div id="pf_form" style="display: none;">
                <h3>Pessoa Física</h3>
                <label>Nome:</label> <input type="text" name="nome" /><br />
                <label>CPF:</label> <input type="text" name="cpf" /><br />
                <label>Data de Nascimento:</label> <input type="date" name="data_nasc" /><br /><br />
            </div>

            <div id="pj_form" style="display: none;">
                <h3>Pessoa Jurídica</h3>
                <label>Nome Fantasia:</label> <input type="text" name="nome_fantasia" /><br />
                <label>Razão Social:</label> <input type="text" name="razao_social" /><br />
                <label>Data de Fundação:</label> <input type="date" name="fundacao" /><br />
                <label>CNPJ:</label> <input type="text" name="cnpj" /><br /><br />
            </div>

            <button type="submit">Criar</button>
        </form>

        <a href="../../index.php">⬅ Voltar ao Menu</a>
    </div>
</body>
</html>
