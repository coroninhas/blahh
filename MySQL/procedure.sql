USE sistema_bancario;

DROP PROCEDURE IF EXISTS clientePF_cadastrar;
DROP PROCEDURE IF EXISTS clientePF_Alterar;
DROP PROCEDURE IF EXISTS clientePJ_Cadastrar;
DROP PROCEDURE IF EXISTS clientePJ_Alterar;
DROP PROCEDURE IF EXISTS clientePF_deletar;
DROP PROCEDURE IF EXISTS clientePF_consultarTodos;
DROP PROCEDURE IF EXISTS clientePF_consultarPorCPF;
DROP PROCEDURE IF EXISTS clientePF_consultarPorId;
DROP PROCEDURE IF EXISTS clientePF_consultarPorEmail;
DROP PROCEDURE IF EXISTS clientePJ_deletar;
DROP PROCEDURE IF EXISTS clientePJ_consultarTodos;
DROP PROCEDURE IF EXISTS clientePJ_consultarPorCNPJ;
DROP PROCEDURE IF EXISTS clientePJ_consultarPorId;
DROP PROCEDURE IF EXISTS clientePJ_consultarPorEmail;
DROP PROCEDURE IF EXISTS contas_cadastrar;
DROP PROCEDURE IF EXISTS contas_alterar;
DROP PROCEDURE IF EXISTS contas_deletar;
DROP PROCEDURE IF EXISTS contas_consultarPorId;     
DROP PROCEDURE IF EXISTS contas_consultarPorCliente;
DROP PROCEDURE IF EXISTS transacao_depositar;
DROP PROCEDURE IF EXISTS transacao_transferir;

DELIMITER $$

CREATE PROCEDURE clientePF_cadastrar (
    IN p_nome VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_telefone VARCHAR(15),
    IN p_endereco VARCHAR(255),
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_cpf VARCHAR(14),
    IN p_data_nascimento DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    INSERT INTO Clientes (nome, email, telefone, endereco, username, password)
    VALUES (p_nome, p_email, p_telefone, p_endereco, p_username, p_password);

    SET @last_id = LAST_INSERT_ID();

    INSERT INTO Clientes_PF (cliente_id, cpf, data_nascimento)
    VALUES (@last_id, p_cpf, p_data_nascimento);

    COMMIT;
END$$

CREATE PROCEDURE clientePF_Alterar(
    IN p_id          INT UNSIGNED,
    IN p_nome        VARCHAR(100),
    IN p_email       VARCHAR(100),
    IN p_telefone    VARCHAR(15),
    IN p_endereco    VARCHAR(255),
    IN p_username    VARCHAR(50),
    IN p_password    VARCHAR(255),
    IN p_cpf         VARCHAR(14),
    IN p_data_nascimento DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    UPDATE Clientes SET 
        nome = p_nome,
        email = p_email,
        telefone = p_telefone,
        endereco = p_endereco,
        username = p_username,
        password = p_password
    WHERE id = p_id;

    UPDATE Clientes_PF SET 
        cpf = p_cpf,
        data_nascimento = p_data_nascimento
    WHERE cliente_id = p_id;

    COMMIT;
END$$



DELIMITER $$


CREATE PROCEDURE clientePJ_Cadastrar  (
    IN p_nome_fantasia VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_telefone VARCHAR(15),
    IN p_endereco VARCHAR(255),
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_cnpj VARCHAR(18),
    IN p_razao_social VARCHAR(255),
    IN p_fundacao DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    INSERT INTO Clientes (nome, email, telefone, endereco, username, password)
    VALUES (p_nome_fantasia, p_email, p_telefone, p_endereco, p_username, p_password);

    SET @last_id = LAST_INSERT_ID();

    INSERT INTO Clientes_PJ (cliente_id, nome_fantasia, cnpj, razao_social, data_fundacao)
    VALUES (@last_id, p_nome_fantasia, p_cnpj, p_razao_social, p_fundacao);

    COMMIT;
END$$

DELIMITER $$

CREATE PROCEDURE clientePJ_Alterar(
    IN p_id            INT UNSIGNED,
    IN p_nome          VARCHAR(100),
    IN p_email         VARCHAR(100),
    IN p_telefone      VARCHAR(15),
    IN p_endereco      VARCHAR(255),
    IN p_username      VARCHAR(50),
    IN p_password      VARCHAR(255),
    IN p_cnpj          VARCHAR(18),
    IN p_razao_social  VARCHAR(255),
    IN p_data_fundacao DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    UPDATE Clientes SET 
        nome = p_nome,
        email = p_email,
        telefone = p_telefone,
        endereco = p_endereco,
        username = p_username,
        password = p_password
    WHERE id = p_id;

    UPDATE Clientes_PJ SET 
        cnpj = p_cnpj,
        razao_social = p_razao_social,
        data_fundacao = p_data_fundacao
    WHERE cliente_id = p_id;

    COMMIT;
END$$

DELIMITER $$

CREATE PROCEDURE clientePF_deletar(
    IN p_id INT UNSIGNED
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
        DELETE FROM Clientes WHERE id = p_id;
    COMMIT;
END$$

CREATE PROCEDURE clientePF_consultarTodos(
    IN p_nome_filter VARCHAR(100)
)
BEGIN
    SELECT c.id, c.nome, c.email, c.telefone, c.endereco, c.username, c.created_at, c.updated_at,
           pf.cpf, pf.data_nascimento
    FROM Clientes c
    JOIN Clientes_PF pf ON pf.cliente_id = c.id
    WHERE c.nome LIKE CONCAT('%', p_nome_filter, '%');
END$$

DELIMITER $$



CREATE PROCEDURE clientePF_consultarPorCPF(
    IN p_cpf VARCHAR(14)
)
BEGIN
    SELECT c.*, pf.cpf, pf.data_nascimento
    FROM Clientes c
    JOIN Clientes_PF pf ON pf.cliente_id = c.id
    WHERE pf.cpf = p_cpf;
END$$

CREATE PROCEDURE clientePF_consultarPorId(
    IN p_id INT UNSIGNED
)
BEGIN
    SELECT c.*, pf.cpf, pf.data_nascimento
    FROM Clientes c
    LEFT JOIN Clientes_PF pf ON pf.cliente_id = c.id
    WHERE c.id = p_id;
END$$


DELIMITER $$

CREATE PROCEDURE clientePF_consultarPorEmail(
    IN p_email VARCHAR(100)
)
BEGIN
    SELECT c.*, pf.cpf, pf.data_nascimento
    FROM Clientes c
    LEFT JOIN Clientes_PF pf ON pf.cliente_id = c.id
    WHERE c.email = p_email;
END$$

CREATE PROCEDURE clientePJ_deletar(
    IN p_id INT UNSIGNED
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
        DELETE FROM Clientes WHERE id = p_id;
    COMMIT;
END$$

DELIMITER $$

CREATE PROCEDURE clientePJ_consultarTodos(
    IN p_nome_filter VARCHAR(100),
    IN p_razao_filter VARCHAR(100)
)
BEGIN
    SELECT c.id, c.nome, c.email, c.telefone, c.endereco, c.username, c.created_at, c.updated_at,
           pj.cnpj, pj.razao_social, pj.data_fundacao
    FROM Clientes c
    JOIN Clientes_PJ pj ON pj.cliente_id = c.id
    WHERE c.nome LIKE CONCAT('%', p_nome_filter, '%')
       OR pj.razao_social LIKE CONCAT('%', p_razao_filter, '%');
END$$

DELIMITER $$

CREATE PROCEDURE clientePJ_consultarPorCNPJ(
    IN p_cnpj VARCHAR(18)
)
BEGIN
    SELECT c.*, pj.cnpj, pj.razao_social, pj.data_fundacao
    FROM Clientes c
    JOIN Clientes_PJ pj ON pj.cliente_id = c.id
    WHERE pj.cnpj = p_cnpj;
END$$

DELIMITER  $$



CREATE PROCEDURE clientePJ_consultarPorId(
    IN p_id INT UNSIGNED
)
BEGIN
    SELECT c.*, pj.cnpj, pj.razao_social, pj.data_fundacao
    FROM Clientes c
    LEFT JOIN Clientes_PJ pj ON pj.cliente_id = c.id
    WHERE c.id = p_id;
END$$

CREATE PROCEDURE clientePJ_consultarPorEmail(
    IN p_email VARCHAR(100)
)
BEGIN
    SELECT c.*, pj.cnpj, pj.razao_social, pj.data_fundacao
    FROM Clientes c
    LEFT JOIN Clientes_PJ pj ON pj.cliente_id = c.id
    WHERE c.email = p_email;
END$$

DELIMITER $$

CREATE PROCEDURE contas_cadastrar(
    IN p_cliente_id INT,
    IN p_tipo_conta ENUM('corrente','poupanca'),
    IN p_saldo DECIMAL(15,2),
    IN p_limite DECIMAL(15,2)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
        INSERT INTO Contas (cliente_id, tipo_conta, saldo, limite)
        VALUES (p_cliente_id, p_tipo_conta, COALESCE(p_saldo,0.00), COALESCE(p_limite,0.00));
        SET @new_id = LAST_INSERT_ID();
    COMMIT;
   
    SELECT @new_id AS conta_id;
END$$

DELIMITER   $$


CREATE PROCEDURE contas_alterar(
    IN p_id INT,
    IN p_tipo_conta ENUM('corrente','poupanca'),
    IN p_saldo DECIMAL(15,2),
    IN p_limite DECIMAL(15,2),
    IN p_status ENUM('ativa','inativa')
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
        UPDATE Contas SET
            tipo_conta = COALESCE(p_tipo_conta, tipo_conta),
            saldo = COALESCE(p_saldo, saldo),
            limite = COALESCE(p_limite, limite),
            status = COALESCE(p_status, status),
            updated_at = CURRENT_TIMESTAMP
        WHERE id = p_id;
    COMMIT;
END$$

DELIMITER $$


CREATE PROCEDURE contas_deletar(
    IN p_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
        DELETE FROM Contas WHERE id = p_id;
    COMMIT;
END$$

DELIMITER $$

CREATE PROCEDURE contas_consultarPorId(
    IN p_id INT
)
BEGIN
    SELECT * FROM Contas WHERE id = p_id;
END$$

DELIMITER $$

CREATE PROCEDURE contas_consultarPorCliente(
    IN p_cliente_id INT
)
BEGIN
    SELECT * FROM Contas WHERE cliente_id = p_cliente_id;
END$$

DELIMITER $$



CREATE PROCEDURE transacao_depositar(
    IN p_conta_id INT,
    IN p_valor DECIMAL(15,2),
    IN p_descricao VARCHAR(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
        UPDATE Contas
        SET saldo = saldo + p_valor, updated_at = CURRENT_TIMESTAMP
        WHERE id = p_conta_id;
        INSERT INTO Transacoes (conta_id, tipo, valor, descricao)
        VALUES (p_conta_id, 'deposito', p_valor, p_descricao);
    COMMIT;
END$$



DELIMITER $$

CREATE PROCEDURE transacao_transferir(
    IN p_conta_origem INT,
    IN p_conta_destino INT,
    IN p_valor DECIMAL(15,2),
    IN p_descricao VARCHAR(255)
)
BEGIN
    DECLARE v_saldo DECIMAL(15,2);
    DECLARE v_limite DECIMAL(15,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;
        SELECT saldo, limite INTO v_saldo, v_limite FROM Contas WHERE id = p_conta_origem FOR UPDATE;

        IF v_saldo + COALESCE(v_limite,0) < p_valor THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente para transferencia';
        END IF;

      
        UPDATE Contas
        SET saldo = saldo - p_valor, updated_at = CURRENT_TIMESTAMP
        WHERE id = p_conta_origem;

    
        UPDATE Contas
        SET saldo = saldo + p_valor, updated_at = CURRENT_TIMESTAMP
        WHERE id = p_conta_destino;

      
        INSERT INTO Transacoes (conta_id, tipo, valor, descricao)
        VALUES (p_conta_origem, 'transferencia', -p_valor, CONCAT('Transferência para conta ', p_conta_destino, IF(p_descricao IS NOT NULL, CONCAT(' - ', p_descricao), '')));

        INSERT INTO Transacoes (conta_id, tipo, valor, descricao)
        VALUES (p_conta_destino, 'transferencia', p_valor, CONCAT('Transferência de conta ', p_conta_origem, IF(p_descricao IS NOT NULL, CONCAT(' - ', p_descricao), '')));
    COMMIT;
END$$

DELIMITER $$