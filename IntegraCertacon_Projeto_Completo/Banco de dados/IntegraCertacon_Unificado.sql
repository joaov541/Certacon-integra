/* ================================================================
   INTEGRACERTACON - SCRIPT UNIFICADO
   Conteúdo consolidado dos quatro scripts SQL originais.
   Execute no SQL Server Management Studio (SSMS).
   Os blocos mantêm a ordem original; leia as observações antes de executar.
   ================================================================ */


/* ==================== INÍCIO: IntegraCertacon.sql ==================== */

CREATE DATABASE IntegraCertacon
GO

USE IntegraCertacon;
GO

CREATE TABLE dbo.USUARIO
(
    Usuario_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_USUARIO_Id DEFAULT NEWID(),
    Nome NVARCHAR(150) NOT NULL,
    Email NVARCHAR(256) NOT NULL,
    SenhaHash NVARCHAR(500) NOT NULL,
    Ativo BIT NOT NULL CONSTRAINT DF_USUARIO_Ativo DEFAULT 1,
    RazaoSocial NVARCHAR(200) NULL,
    CNPJ NVARCHAR(14) NULL,
    TelefoneContato NVARCHAR(30) NULL,
    DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_USUARIO_DataCriacao DEFAULT SYSDATETIME(),
    CONSTRAINT PK_USUARIO PRIMARY KEY (Usuario_Id),
    CONSTRAINT UQ_USUARIO_Email UNIQUE (Email),
    CONSTRAINT CK_USUARIO_CNPJ CHECK (CNPJ IS NULL OR LEN(CNPJ) = 14)
);
GO

CREATE TABLE dbo.PERFIL
(
    Perfil_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_PERFIL_Id DEFAULT NEWID(),
    Nome NVARCHAR(100) NOT NULL,
    Descricao NVARCHAR(300) NULL,
    Ativo BIT NOT NULL CONSTRAINT DF_PERFIL_Ativo DEFAULT 1,
    DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_PERFIL_DataCriacao DEFAULT SYSDATETIME(),
    CONSTRAINT PK_PERFIL PRIMARY KEY (Perfil_Id),
    CONSTRAINT UQ_PERFIL_Nome UNIQUE (Nome)
);
GO

CREATE TABLE dbo.USUARIO_PERFIL
(
    UsuarioPerfil_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_USUARIO_PERFIL_Id DEFAULT NEWID(),
    Usuario_Id UNIQUEIDENTIFIER NOT NULL,
    Perfil_Id UNIQUEIDENTIFIER NOT NULL,
    DataAtribuicao DATETIME2 NOT NULL CONSTRAINT DF_USUARIO_PERFIL_Data DEFAULT SYSDATETIME(),
    CONSTRAINT PK_USUARIO_PERFIL PRIMARY KEY (UsuarioPerfil_Id),
    CONSTRAINT FK_USUARIO_PERFIL_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
    CONSTRAINT FK_USUARIO_PERFIL_PERFIL FOREIGN KEY (Perfil_Id) REFERENCES dbo.PERFIL(Perfil_Id),
    CONSTRAINT UQ_USUARIO_PERFIL UNIQUE (Usuario_Id, Perfil_Id)
);
GO

CREATE TABLE dbo.TEMA
(
    Tema_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_TEMA_Id DEFAULT NEWID(),
    Nome NVARCHAR(150) NOT NULL,
    Descricao NVARCHAR(400) NULL,
    Ativo BIT NOT NULL CONSTRAINT DF_TEMA_Ativo DEFAULT 1,
    DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_TEMA_DataCriacao DEFAULT SYSDATETIME(),
    DataAtualizacao DATETIME2 NULL,
    CONSTRAINT PK_TEMA PRIMARY KEY (Tema_Id),
    CONSTRAINT UQ_TEMA_Nome UNIQUE (Nome)
);
GO

CREATE TABLE dbo.ARTIGO
(
    Artigo_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_ARTIGO_Id DEFAULT NEWID(),
    Tema_Id UNIQUEIDENTIFIER NOT NULL,
    AutorUsuario_Id UNIQUEIDENTIFIER NOT NULL,
    Titulo NVARCHAR(200) NOT NULL,
    Resumo NVARCHAR(500) NULL,
    Conteudo NVARCHAR(MAX) NOT NULL,
    Visibilidade NVARCHAR(20) NOT NULL CONSTRAINT DF_ARTIGO_Visibilidade DEFAULT 'PUBLICO',
    Status NVARCHAR(30) NOT NULL CONSTRAINT DF_ARTIGO_Status DEFAULT 'RASCUNHO',
    DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_ARTIGO_DataCriacao DEFAULT SYSDATETIME(),
    DataAtualizacao DATETIME2 NULL,
    DataPublicacao DATETIME2 NULL,
    CONSTRAINT PK_ARTIGO PRIMARY KEY (Artigo_Id),
    CONSTRAINT FK_ARTIGO_TEMA FOREIGN KEY (Tema_Id) REFERENCES dbo.TEMA(Tema_Id),
    CONSTRAINT FK_ARTIGO_USUARIO FOREIGN KEY (AutorUsuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
    CONSTRAINT CK_ARTIGO_Visibilidade CHECK (Visibilidade IN ('PUBLICO', 'EXCLUSIVO')),
    CONSTRAINT CK_ARTIGO_Status CHECK (Status IN ('RASCUNHO', 'EM_REVISAO', 'APROVADO', 'REJEITADO', 'PUBLICADO', 'ARQUIVADO'))
);
GO

CREATE TABLE dbo.REVISAO_ARTIGO
(
    RevisaoArtigo_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_REVISAO_ARTIGO_Id DEFAULT NEWID(),
    Artigo_Id UNIQUEIDENTIFIER NOT NULL,
    Usuario_Id UNIQUEIDENTIFIER NOT NULL,
    Status NVARCHAR(30) NOT NULL,
    Comentario NVARCHAR(MAX) NULL,
    StatusAnterior NVARCHAR(30) NULL,
    StatusNovo NVARCHAR(30) NOT NULL,
    DataRevisao DATETIME2 NOT NULL CONSTRAINT DF_REVISAO_ARTIGO_Data DEFAULT SYSDATETIME(),
    CONSTRAINT PK_REVISAO_ARTIGO PRIMARY KEY (RevisaoArtigo_Id),
    CONSTRAINT FK_REVISAO_ARTIGO_ARTIGO FOREIGN KEY (Artigo_Id) REFERENCES dbo.ARTIGO(Artigo_Id),
    CONSTRAINT FK_REVISAO_ARTIGO_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
    CONSTRAINT CK_REVISAO_ARTIGO_Status CHECK (Status IN ('APROVADA', 'REJEITADA', 'AJUSTES_SOLICITADOS')),
    CONSTRAINT CK_REVISAO_ARTIGO_StatusNovo CHECK (StatusNovo IN ('RASCUNHO', 'EM_REVISAO', 'APROVADO', 'REJEITADO', 'PUBLICADO', 'ARQUIVADO'))
);
GO

CREATE TABLE dbo.NOTA_FISCAL
(
    NotaFiscal_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_NOTA_FISCAL_Id DEFAULT NEWID(),
    Usuario_Id UNIQUEIDENTIFIER NOT NULL,
    Numero NVARCHAR(30) NOT NULL,
    Serie NVARCHAR(10) NULL,
    ChaveAcesso NVARCHAR(44) NULL,
    CNPJEmitente NVARCHAR(14) NULL,
    CNPJDestinatario NVARCHAR(14) NULL,
    DataEmissao DATETIME2 NULL,
    ValorTotal DECIMAL(18,2) NOT NULL CONSTRAINT DF_NOTA_FISCAL_Valor DEFAULT 0,
    Status NVARCHAR(30) NOT NULL CONSTRAINT DF_NOTA_FISCAL_Status DEFAULT 'IMPORTADA',
    CaminhoArquivo NVARCHAR(500) NULL,
    DataEnvio DATETIME2 NOT NULL CONSTRAINT DF_NOTA_FISCAL_DataEnvio DEFAULT SYSDATETIME(),
    CONSTRAINT PK_NOTA_FISCAL PRIMARY KEY (NotaFiscal_Id),
    CONSTRAINT FK_NOTA_FISCAL_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
    CONSTRAINT UQ_NOTA_FISCAL_ChaveAcesso UNIQUE (ChaveAcesso),
    CONSTRAINT CK_NOTA_FISCAL_Status CHECK (Status IN ('IMPORTADA', 'VALIDADA', 'REJEITADA')),
    CONSTRAINT CK_NOTA_FISCAL_Valor CHECK (ValorTotal >= 0),
    CONSTRAINT CK_NOTA_FISCAL_CNPJEmitente CHECK (CNPJEmitente IS NULL OR LEN(CNPJEmitente) = 14),
    CONSTRAINT CK_NOTA_FISCAL_CNPJDestinatario CHECK (CNPJDestinatario IS NULL OR LEN(CNPJDestinatario) = 14)
);
GO

CREATE TABLE dbo.ITEM_NOTA_FISCAL
(
    ItemNotaFiscal_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_ITEM_NOTA_FISCAL_Id DEFAULT NEWID(),
    NotaFiscal_Id UNIQUEIDENTIFIER NOT NULL,
    NumeroItem INT NOT NULL,
    CodigoProduto NVARCHAR(60) NULL,
    Descricao NVARCHAR(300) NOT NULL,
    NCM NVARCHAR(10) NULL,
    CFOP NVARCHAR(10) NULL,
    Quantidade DECIMAL(18,4) NOT NULL,
    ValorUnitario DECIMAL(18,4) NOT NULL,
    ValorTotal DECIMAL(18,2) NOT NULL,
    CONSTRAINT PK_ITEM_NOTA_FISCAL PRIMARY KEY (ItemNotaFiscal_Id),
    CONSTRAINT FK_ITEM_NOTA_FISCAL_NOTA_FISCAL FOREIGN KEY (NotaFiscal_Id) REFERENCES dbo.NOTA_FISCAL(NotaFiscal_Id),
    CONSTRAINT UQ_ITEM_NOTA_FISCAL UNIQUE (NotaFiscal_Id, NumeroItem),
    CONSTRAINT CK_ITEM_NOTA_FISCAL_Quantidade CHECK (Quantidade > 0),
    CONSTRAINT CK_ITEM_NOTA_FISCAL_ValorUnitario CHECK (ValorUnitario >= 0),
    CONSTRAINT CK_ITEM_NOTA_FISCAL_ValorTotal CHECK (ValorTotal >= 0)
);
GO

CREATE TABLE dbo.LOG_AUDITORIA
(
    LogAuditoria_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_LOG_AUDITORIA_Id DEFAULT NEWID(),
    Usuario_Id UNIQUEIDENTIFIER NULL,
    Acao NVARCHAR(100) NOT NULL,
    TabelaAfetada NVARCHAR(100) NULL,
    Registro_Id UNIQUEIDENTIFIER NULL,
    EnderecoIP NVARCHAR(45) NULL,
    Detalhes NVARCHAR(MAX) NULL,
    DataHora DATETIME2 NOT NULL CONSTRAINT DF_LOG_AUDITORIA_DataHora DEFAULT SYSDATETIME(),
    CONSTRAINT PK_LOG_AUDITORIA PRIMARY KEY (LogAuditoria_Id),
    CONSTRAINT FK_LOG_AUDITORIA_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id)
);
GO

-- Índices para as consultas mais comuns
CREATE INDEX IX_ARTIGO_Tema_Id ON dbo.ARTIGO(Tema_Id);
CREATE INDEX IX_ARTIGO_AutorUsuario_Id ON dbo.ARTIGO(AutorUsuario_Id);
CREATE INDEX IX_REVISAO_ARTIGO_Artigo_Id ON dbo.REVISAO_ARTIGO(Artigo_Id);
CREATE INDEX IX_NOTA_FISCAL_Usuario_Id ON dbo.NOTA_FISCAL(Usuario_Id);
CREATE INDEX IX_ITEM_NOTA_FISCAL_NotaFiscal_Id ON dbo.ITEM_NOTA_FISCAL(NotaFiscal_Id);
CREATE INDEX IX_LOG_AUDITORIA_Usuario_Id ON dbo.LOG_AUDITORIA(Usuario_Id);
CREATE INDEX IX_LOG_AUDITORIA_DataHora ON dbo.LOG_AUDITORIA(DataHora);
GO

-- Perfis iniciais
INSERT INTO dbo.PERFIL (Nome, Descricao)
VALUES
('Administrador', 'Gerencia usuarios, perfis, temas e auditoria.'),
('Coordenador Fiscal', 'Revisa, aprova e publica artigos.'),
('Analista SPED', 'Cria artigos sobre SPED EFD e EFD-Contribuicoes.'),
('Analista de Documentos Fiscais', 'Cria artigos sobre NF-e, NFP e XML.'),
('Analista de Reforma Tributaria', 'Cria artigos sobre Reforma Tributaria.'),
('Cliente', 'Consulta conteudos e notas fiscais vinculadas ao proprio usuario.');
GO

-- Temas iniciais
INSERT INTO dbo.TEMA (Nome, Descricao)
VALUES
('Reforma Tributaria', 'Conteudos sobre a transicao IBS e CBS.'),
('SPED EFD', 'Conteudos sobre SPED EFD.'),
('EFD-Contribuicoes', 'Conteudos sobre EFD-Contribuicoes.'),
('NF-e', 'Conteudos sobre Nota Fiscal Eletronica.'),
('NFP', 'Conteudos sobre Nota Fiscal Paulista.'),
('XML', 'Conteudos e orientacoes sobre arquivos XML.');
GO
EXEC sp_help 'dbo.ARTIGO';


SELECT Tema_Id, Nome
FROM dbo.TEMA;

SELECT Usuario_Id, Nome, Email
FROM dbo.USUARIO;


SELECT
    Artigo_Id,
    Titulo,
    Status,
    Visibilidade,
    Data_Criacao
FROM dbo.ARTIGO
WHERE Status = 'RASCUNHO'
ORDER BY Data_Criacao DESC;



/* ===================== FIM: IntegraCertacon.sql ===================== */


/* ==================== INÍCIO: SQLQuery1.sql ==================== */


USE IntegraCertacon;
GO

DECLARE @TemaId UNIQUEIDENTIFIER;
DECLARE @UsuarioId UNIQUEIDENTIFIER;

SELECT TOP 1 @TemaId = Tema_Id
FROM dbo.TEMA
ORDER BY Nome;

SELECT TOP 1 @UsuarioId = Usuario_Id
FROM dbo.USUARIO
ORDER BY DataCriacao;

IF @TemaId IS NULL OR @UsuarioId IS NULL
BEGIN
    PRINT 'Cadastre pelo menos um tema e um usuario antes de continuar.';
END
ELSE
BEGIN
    INSERT INTO dbo.ARTIGO
    (
        Tema_Id,
        AutorUsuario_Id,
        Titulo,
        Resumo,
        Conteudo,
        Visibilidade,
        Status,
        DataPublicacao
    )
    VALUES
    (
        @TemaId,
        @UsuarioId,
        'Artigo publico de teste',
        'Teste de conteudo publico.',
        'Este artigo pode ser consultado por visitantes e usuarios autenticados.',
        'PUBLICO',
        'PUBLICADO',
        SYSDATETIME()
    ),
    (
        @TemaId,
        @UsuarioId,
        'Artigo exclusivo de teste',
        'Teste de conteudo exclusivo.',
        'Este artigo pode ser consultado apenas por usuarios autenticados.',
        'EXCLUSIVO',
        'PUBLICADO',
        SYSDATETIME()
    ),
    (
        @TemaId,
        @UsuarioId,
        'Artigo em rascunho',
        'Teste de artigo ainda nao publicado.',
        'Este conteudo ainda esta em preparacao.',
        'PUBLICO',
        'RASCUNHO',
        NULL
    );

    PRINT 'Artigos de teste cadastrados.';
END;
GO




SELECT
    Titulo,
    Visibilidade,
    Status,
    DataPublicacao
FROM dbo.ARTIGO
ORDER BY DataCriacao DESC;




SELECT
    Artigo_Id,
    Titulo,
    Visibilidade,
    Status,
    AutorUsuario_Id
FROM dbo.ARTIGO;



SELECT
    Artigo_Id,
    Titulo,
    Visibilidade,
    Status,
    Tema_Id,
    AutorUsuario_Id
FROM dbo.ARTIGO
WHERE Visibilidade = 'EXCLUSIVO';



USE IntegraCertacon;
GO

EXEC sp_help 'dbo.USUARIO_PERFIL';
GO

EXEC sp_help 'dbo.PERFIL';
GO

EXEC sp_help 'dbo.USUARIO';
GO



SELECT *
FROM dbo.PERFIL;

SELECT *
FROM dbo.USUARIO;

SELECT *
FROM dbo.USUARIO_PERFIL;


SELECT *
FROM NOTA_FISCAL;

SELECT TOP 10
    NotaFiscal_Id,
    Numero,
    ChaveAcesso,
    Cnpjemitente,
    Cnpjdestinatario,
    Status,
    CaminhoArquivo,
    DataEnvio
FROM NOTA_FISCAL
ORDER BY DataEnvio DESC;




SELECT
    NotaFiscal_Id,
    Numero,
    ChaveAcesso,
    Cnpjemitente,
    Cnpjdestinatario,
    Status,
    DataEnvio
FROM NOTA_FISCAL
WHERE Cnpjemitente LIKE '%[A-Z]%'
   OR ChaveAcesso LIKE '%[A-Z]%'
ORDER BY DataEnvio DESC;



ALTER TABLE dbo.NOTA_FISCAL
DROP CONSTRAINT CK_NOTA_FISCAL_CNPJDestinatario;

ALTER TABLE dbo.NOTA_FISCAL
ADD CONSTRAINT CK_NOTA_FISCAL_CNPJDestinatario
CHECK (
    CNPJDestinatario IS NULL
    OR LEN(CNPJDestinatario) IN (11, 14)
);


SELECT
    NotaFiscal_Id,
    Numero,
    ChaveAcesso,
    CNPJEmitente,
    CNPJDestinatario,
    ValorTotal,
    Status
FROM NOTA_FISCAL
WHERE NotaFiscal_Id = '33f5a3c2-a3d1-43db-a831-4b7c6768b8b6';

SELECT *
FROM ITEM_NOTA_FISCAL
WHERE NotaFiscal_Id = '33f5a3c2-a3d1-43db-a831-4b7c6768b8b6';








SELECT
    Artigo_Id,
    Titulo,
    Tema_Id,
    AutorUsuario_Id,
    Visibilidade,
    Status,
    DataCriacao
FROM ARTIGO
ORDER BY DataCriacao DESC;




ALTER TABLE ARTIGO
ADD
    NomeArquivo NVARCHAR(255) NULL,
    CaminhoArquivo NVARCHAR(500) NULL,
    TipoConteudo NVARCHAR(150) NULL,
    TamanhoArquivo BIGINT NULL;






    ALTER TABLE ARTIGO
ADD
    NomeArquivo NVARCHAR(255) NULL,
    CaminhoArquivo NVARCHAR(500) NULL,
    TipoConteudo NVARCHAR(150) NULL,
    TamanhoArquivo BIGINT NULL;

/* ===================== FIM: SQLQuery1.sql ===================== */


/* ==================== INÍCIO: SQLQuery2.sql ==================== */


USE IntegraCertacon;
GO

DECLARE @UsuarioId UNIQUEIDENTIFIER;
DECLARE @PerfilId UNIQUEIDENTIFIER;

SELECT @UsuarioId = Usuario_Id
FROM dbo.USUARIO
WHERE Email = 'admin@integra.local';

SELECT @PerfilId = Perfil_Id
FROM dbo.PERFIL
WHERE Nome = 'Administrador';

IF @UsuarioId IS NOT NULL AND @PerfilId IS NOT NULL
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.USUARIO_PERFIL
        WHERE Usuario_Id = @UsuarioId
          AND Perfil_Id = @PerfilId
    )
    BEGIN
        INSERT INTO dbo.USUARIO_PERFIL
            (Usuario_Id, Perfil_Id)
        VALUES
            (@UsuarioId, @PerfilId);

        PRINT 'Perfil Administrador associado ao usuario.';
    END
    ELSE
    BEGIN
        PRINT 'O usuario ja possui esse perfil.';
    END
END
ELSE
BEGIN
    PRINT 'Usuario ou perfil nao encontrado.';
END;
GO









SELECT
    U.Nome AS Usuario,
    U.Email,
    P.Nome AS Perfil,
    UP.DataAtribuicao
FROM dbo.USUARIO_PERFIL UP
INNER JOIN dbo.USUARIO U
    ON U.Usuario_Id = UP.Usuario_Id
INNER JOIN dbo.PERFIL P
    ON P.Perfil_Id = UP.Perfil_Id;



    
SELECT
    Titulo,
    Visibilidade,
    Status,
    AutorUsuario_Id,
    Tema_Id
FROM dbo.ARTIGO
ORDER BY DataCriacao DESC;



SELECT Artigo_Id, Titulo, Status
FROM dbo.ARTIGO
WHERE Status = 'RASCUNHO';

USE IntegraCertacon;
GO

SELECT
    Artigo_Id,
    Titulo,
    Status,
    Visibilidade,
    DataAtualizacao,
    DataPublicacao
FROM dbo.ARTIGO
ORDER BY DataCriacao DESC;

SELECT
    Artigo_Id,
    Titulo,
    Status,
    DataPublicacao
FROM dbo.ARTIGO
WHERE Artigo_Id = 'E7576BC0-F189-4A4B-8708-225C7725EDC3';

SELECT
    u.Nome,
    u.Email,
    p.Nome AS Perfil
FROM dbo.USUARIO u
INNER JOIN dbo.USUARIO_PERFIL up
    ON up.Usuario_Id = u.Usuario_Id
INNER JOIN dbo.PERFIL p
    ON p.Perfil_Id = up.Perfil_Id
ORDER BY u.Nome;

SELECT *
FROM dbo.PERFIL;
GO


SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'PERFIL'
ORDER BY ORDINAL_POSITION;
GO


SELECT
    u.Nome,
    u.Email,
    p.Nome AS Perfil,
    u.Ativo
FROM dbo.USUARIO u
INNER JOIN dbo.USUARIO_PERFIL up
    ON up.Usuario_Id = u.Usuario_Id
INNER JOIN dbo.PERFIL p
    ON p.Perfil_Id = up.Perfil_Id
ORDER BY p.Nome;


SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ARTIGO';


SELECT
    Artigo_Id,
    Titulo,
    Status,
    Visibilidade
FROM dbo.ARTIGO
WHERE Status = 'RASCUNHO';


USE IntegraCertacon;
GO

SELECT
    Artigo_Id,
    Titulo,
    Status,
    Visibilidade,
    DataCriacao
FROM dbo.ARTIGO
WHERE Status = 'RASCUNHO'
ORDER BY DataCriacao DESC;




SELECT
    Artigo_Id,
    Titulo,
    Status
FROM dbo.ARTIGO
WHERE Artigo_Id = '366D6CFD-71B5-42FB-B094-B160D7BF0BCE';



USE IntegraCertacon;
GO

SELECT
    Artigo_Id,
    Titulo,
    Status,
    DataAtualizacao
FROM dbo.ARTIGO
WHERE Artigo_Id = '366D6CFD-71B5-42FB-B094-B160D7BF0BCE';



SELECT
    Artigo_Id,
    Titulo,
    Status,
    DataPublicacao
FROM dbo.ARTIGO
WHERE Artigo_Id = '366D6CFD-71B5-42FB-B094-B160D7BF0BCE';


SELECT
    NotaFiscal_Id,
    Usuario_Id,
    Numero,
    Status,
    ValorTotal
FROM dbo.NOTA_FISCAL;





SELECT
    Usuario_Id,
    Nome,
    Email
FROM dbo.USUARIO



DECLARE @UsuarioId UNIQUEIDENTIFIER =
    'D47E14EF-DF9E-4BFE-BB5D-48ED4FC9A5F4';

DECLARE @NotaFiscalId UNIQUEIDENTIFIER = NEWID();

INSERT INTO dbo.NOTA_FISCAL
(
    NotaFiscal_Id,
    Usuario_Id,
    Numero,
    Serie,
    ChaveAcesso,
    CNPJEmitente,
    CNPJDestinatario,
    DataEmissao,
    ValorTotal,
    Status,
    CaminhoArquivo,
    DataEnvio
)
VALUES
(
    @NotaFiscalId,
    @UsuarioId,
    '1001',
    '1',
    NULL,
    '12345678000195',
    '98765432000110',
    GETDATE(),
    150.00,
    'PROCESSADO',
    NULL,
    GETDATE()
);




SELECT
    name AS Restricao,
    definition AS ValoresPermitidos
FROM sys.check_constraints
WHERE name = 'CK_NOTA_FISCAL_Status';





USE IntegraCertacon;
GO

DECLARE @UsuarioId UNIQUEIDENTIFIER;
DECLARE @NotaFiscalId UNIQUEIDENTIFIER = NEWID();

SELECT @UsuarioId = Usuario_Id
FROM dbo.USUARIO
WHERE Email = 'cliente@integra.local';

IF @UsuarioId IS NULL
BEGIN
    PRINT 'Cliente nao encontrado.';
    RETURN;
END;

INSERT INTO dbo.NOTA_FISCAL
(
    NotaFiscal_Id,
    Usuario_Id,
    Numero,
    Serie,
    ChaveAcesso,
    CNPJEmitente,
    CNPJDestinatario,
    DataEmissao,
    ValorTotal,
    Status,
    CaminhoArquivo,
    DataEnvio
)
VALUES
(
    @NotaFiscalId,
    @UsuarioId,
    '1001',
    '1',
    NULL,
    '12345678000195',
    '98765432000110',
    GETDATE(),
    150.00,
    'IMPORTADA',
    NULL,
    GETDATE()
);

INSERT INTO dbo.ITEM_NOTA_FISCAL
(
    ItemNotaFiscal_Id,
    NotaFiscal_Id,
    NumeroItem,
    CodigoProduto,
    Descricao,
    NCM,
    CFOP,
    Quantidade,
    ValorUnitario,
    ValorTotal
)
VALUES
(
    NEWID(),
    @NotaFiscalId,
    1,
    'PROD001',
    'Produto de teste',
    '00000000',
    '5102',
    2,
    50.00,
    100.00
),
(
    NEWID(),
    @NotaFiscalId,
    2,
    'PROD002',
    'Material de escritorio',
    '00000000',
    '5102',
    1,
    50.00,
    50.00
);

SELECT
    @NotaFiscalId AS NotaFiscalId,
    @UsuarioId AS UsuarioId;
GO




USE IntegraCertacon;
GO

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE '%Auditoria%';


SELECT TOP 10 *
FROM dbo.LOG_AUDITORIA
ORDER BY DataHora DESC;




USE IntegraCertacon;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'LOG_AUDITORIA'
ORDER BY ORDINAL_POSITION;



USE IntegraCertacon;
GO

SELECT TOP 10
    LogAuditoria_Id,
    Usuario_Id,
    Acao,
    TabelaAfetada,
    Registro_Id,
    EnderecoIP,
    Detalhes,
    DataHora
FROM dbo.LOG_AUDITORIA
WHERE Acao = 'ARTIGO_APROVADO'
ORDER BY DataHora DESC;



SELECT
    Artigo_Id,
    Titulo,
    Status
FROM dbo.ARTIGO
WHERE Status = 'APROVADO';



USE IntegraCertacon;
GO

SELECT TOP 10
    LogAuditoria_Id,
    Usuario_Id,
    Acao,
    TabelaAfetada,
    Registro_Id,
    EnderecoIP,
    Detalhes,
    DataHora
FROM dbo.LOG_AUDITORIA
WHERE Acao = 'ARTIGO_PUBLICADO'
ORDER BY DataHora DESC;





SELECT TOP 10
    LogAuditoria_Id,
    Usuario_Id,
    Acao,
    TabelaAfetada,
    Registro_Id,
    Detalhes,
    DataHora
FROM dbo.LOG_AUDITORIA
WHERE Acao = 'ARTIGO_REJEITADO'
ORDER BY DataHora DESC;




SELECT TOP 10 *
FROM dbo.LOG_AUDITORIA
WHERE Acao = 'ARTIGO_REJEITADO'
ORDER BY DataHora DESC;



SELECT TOP 10 *
FROM dbo.LOG_AUDITORIA
WHERE Acao = 'ARTIGO_AJUSTES_SOLICITADOS'
ORDER BY DataHora DESC;



USE IntegraCertacon;
GO

SELECT TOP 10
    NotaFiscal_Id,
    Usuario_Id,
    Numero,
    Serie,
    ChaveAcesso,
    Status,
    CaminhoArquivo,
    DataEnvio
FROM dbo.NOTA_FISCAL
ORDER BY DataEnvio DESC;


SELECT
    n.Numero,
    n.ChaveAcesso,
    COUNT(i.ItemNotaFiscal_Id) AS QuantidadeItens
FROM dbo.NOTA_FISCAL n
LEFT JOIN dbo.ITEM_NOTA_FISCAL i
    ON i.NotaFiscal_Id = n.NotaFiscal_Id
GROUP BY
    n.Numero,
    n.ChaveAcesso
ORDER BY n.Numero;




SELECT *
FROM dbo.NOTA_FISCAL
WHERE Numero = '1001';


SELECT *
FROM dbo.ITEM_NOTA_FISCAL
WHERE NotaFiscal_Id = '7BF73295-2975-4758-8C13-0F9B4159BB96';



SELECT
    NotaFiscal_Id,
    Numero,
    ChaveAcesso,
    ValorTotal,
    Status,
    CaminhoArquivo
FROM dbo.NOTA_FISCAL
WHERE NotaFiscal_Id =
    '3A4CE39C-4C2A-4F43-843A-A04FDFD0E7DB';



    SELECT *
FROM dbo.ITEM_NOTA_FISCAL
WHERE NotaFiscal_Id =
    '3A4CE39C-4C2A-4F43-843A-A04FDFD0E7DB';




    SELECT
    Numero,
    ChaveAcesso,
    CaminhoArquivo,
    Status
FROM dbo.NOTA_FISCAL
WHERE CaminhoArquivo IS NOT NULL;



SELECT *
FROM dbo.NOTA_FISCAL
ORDER BY DataEnvio DESC;


SELECT TOP 5
    Numero,
    ChaveAcesso,
    Status,
    DataEnvio
FROM dbo.NOTA_FISCAL
ORDER BY DataEnvio DESC;





USE IntegraCertacon;
GO

SELECT
    NotaFiscal_Id,
    Numero,
    ChaveAcesso,
    CaminhoArquivo
FROM dbo.NOTA_FISCAL
ORDER BY Numero;





USE IntegraCertacon;
GO

SELECT
    n.Numero,
    n.ChaveAcesso,
    i.*
FROM dbo.NOTA_FISCAL n
LEFT JOIN dbo.ITEM_NOTA_FISCAL i
    ON i.ItemNotaFiscal_Id = n.NotaFiscal_Id
ORDER BY n.Numero;




USE IntegraCertacon;
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('NOTA_FISCAL', 'ITEM_NOTA_FISCAL')
ORDER BY TABLE_NAME, ORDINAL_POSITION;




USE IntegraCertacon;
GO

SELECT
    n.Numero,
    n.ChaveAcesso,
    i.NumeroItem,
    i.CodigoProduto,
    i.Descricao,
    i.Quantidade,
    i.ValorUnitario,
    i.ValorTotal
FROM dbo.NOTA_FISCAL n
LEFT JOIN dbo.ITEM_NOTA_FISCAL i
    ON i.NotaFiscal_Id = n.NotaFiscal_Id
ORDER BY n.Numero, i.NumeroItem;





SELECT
    Numero,
    ChaveAcesso,
    CaminhoArquivo
FROM dbo.NOTA_FISCAL
WHERE CaminhoArquivo IS NOT NULL;




SELECT
    ChaveAcesso,
    COUNT(*) AS Quantidade
FROM dbo.NOTA_FISCAL
WHERE ChaveAcesso IS NOT NULL
GROUP BY ChaveAcesso
HAVING COUNT(*) > 1;







SELECT
    Numero,
    ChaveAcesso,
    CaminhoArquivo,
    Status
FROM dbo.NOTA_FISCAL
WHERE ChaveAcesso =
    '35261012345678000195550010000000011000000011';



    SELECT
    n.Numero,
    i.NumeroItem,
    i.Descricao,
    i.Quantidade,
    i.ValorUnitario,
    i.ValorTotal
FROM dbo.NOTA_FISCAL n
INNER JOIN dbo.ITEM_NOTA_FISCAL i
    ON n.NotaFiscal_Id = i.NotaFiscal_Id
WHERE n.ChaveAcesso =
    '35261012345678000195550010000000011000000011';




    -- Listar as chaves estrangeiras do banco
SELECT
    OBJECT_NAME(fk.parent_object_id) AS Tabela,
    COL_NAME(
        fkc.parent_object_id,
        fkc.parent_column_id
    ) AS Coluna,
    OBJECT_NAME(fk.referenced_object_id) AS TabelaRelacionada,
    COL_NAME(
        fkc.referenced_object_id,
        fkc.referenced_column_id
    ) AS ColunaRelacionada
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY Tabela;




USE IntegraCertacon;
GO

-- Itens sem nota fiscal correspondente
SELECT i.*
FROM ITEM_NOTA_FISCAL i
LEFT JOIN NOTA_FISCAL n
    ON i.NotaFiscal_Id = n.NotaFiscal_Id
WHERE n.NotaFiscal_Id IS NULL;

-- Notas fiscais sem usuário correspondente
SELECT n.*
FROM NOTA_FISCAL n
LEFT JOIN USUARIO u
    ON n.Usuario_Id = u.Usuario_Id
WHERE u.Usuario_Id IS NULL;

-- Artigos sem tema correspondente
SELECT a.*
FROM ARTIGO a
LEFT JOIN TEMA t
    ON a.Tema_Id = t.Tema_Id
WHERE t.Tema_Id IS NULL;

-- Artigos sem autor correspondente
SELECT a.*
FROM ARTIGO a
LEFT JOIN USUARIO u
    ON a.AutorUsuario_Id = u.Usuario_Id
WHERE u.Usuario_Id IS NULL;







USE IntegraCertacon;
GO

-- Usuários vinculados a perfis inexistentes
SELECT up.*
FROM USUARIO_PERFIL up
LEFT JOIN PERFIL p
    ON up.Perfil_Id = p.Perfil_Id
WHERE p.Perfil_Id IS NULL;

-- Usuários inexistentes nas revisões
SELECT r.*
FROM REVISAO_ARTIGO r
LEFT JOIN USUARIO u
    ON r.Usuario_Id = u.Usuario_Id
WHERE u.Usuario_Id IS NULL;

-- Artigos inexistentes nas revisões
SELECT r.*
FROM REVISAO_ARTIGO r
LEFT JOIN ARTIGO a
    ON r.Artigo_Id = a.Artigo_Id
WHERE a.Artigo_Id IS NULL;

-- Usuários inexistentes nos registros de auditoria
SELECT l.*
FROM LOG_AUDITORIA l
LEFT JOIN USUARIO u
    ON l.Usuario_Id = u.Usuario_Id
WHERE u.Usuario_Id IS NULL;









USE IntegraCertacon;
GO

-- Notas fiscais com valor total negativo
SELECT *
FROM NOTA_FISCAL
WHERE ValorTotal < 0;

-- Itens com quantidade ou valor negativo
SELECT *
FROM ITEM_NOTA_FISCAL
WHERE Quantidade < 0
   OR ValorUnitario < 0
   OR ValorTotal < 0;

-- Notas fiscais sem usuário vinculado
SELECT *
FROM NOTA_FISCAL
WHERE Usuario_Id IS NULL;





USE IntegraCertacon;
GO



USE IntegraCertacon;
GO

SELECT TOP 10
    n.NotaFiscal_Id,
    n.Numero,
    n.Usuario_Id,
    n.ValorTotal,
    n.Status,
    COUNT(i.ItemNotaFiscal_Id) AS QuantidadeItens
FROM NOTA_FISCAL n
LEFT JOIN ITEM_NOTA_FISCAL i
    ON n.NotaFiscal_Id = i.NotaFiscal_Id
GROUP BY
    n.NotaFiscal_Id,
    n.Numero,
    n.Usuario_Id,
    n.ValorTotal,
    n.Status
ORDER BY n.Numero;











USE IntegraCertacon;
GO

SELECT *
FROM NOTA_FISCAL
WHERE NotaFiscal_Id = 'F8CAE4C7-5374-4918-B1F8-E5C69409FBEC';

SELECT *
FROM ITEM_NOTA_FISCAL
WHERE NotaFiscal_Id = 'F8CAE4C7-5374-4918-B1F8-E5C69409FBEC';






USE IntegraCertacon;
GO

ALTER TABLE dbo.NOTA_FISCAL
DROP CONSTRAINT CK_NOTA_FISCAL_Status;
GO

ALTER TABLE dbo.NOTA_FISCAL
ADD CONSTRAINT CK_NOTA_FISCAL_Status
CHECK (
    [Status] IN (
        'IMPORTADA',
        'VALIDADA',
        'REJEITADA',
        'ARQUIVADA'
    )
);
GO








USE IntegraCertacon;
GO

-- 1. Verificar se a nota continua no banco
SELECT
    NotaFiscal_Id,
    Numero,
    Status,
    ValorTotal
FROM dbo.NOTA_FISCAL
WHERE NotaFiscal_Id = 'F8CAE4C7-5374-4918-B1F8-E5C69409FBEC';

-- 2. Verificar se os itens continuam vinculados
SELECT
    ItemNotaFiscal_Id,
    NotaFiscal_Id,
    CodigoProduto,
    Descricao,
    Quantidade,
    ValorTotal
FROM dbo.ITEM_NOTA_FISCAL
WHERE NotaFiscal_Id = 'F8CAE4C7-5374-4918-B1F8-E5C69409FBEC';




USE IntegraCertacon;
GO

SELECT
    NotaFiscal_Id,
    Usuario_Id,
    Status,
    CaminhoArquivo
FROM dbo.NOTA_FISCAL
WHERE NotaFiscal_Id = 'F8CAE4C7-5374-4918-B1F8-E5C69409FBEC';





USE IntegraCertacon;
GO

SELECT
    NotaFiscal_Id,
    Status,
    CaminhoArquivo
FROM dbo.NOTA_FISCAL
WHERE NotaFiscal_Id = 'F8CAE4C7-5374-4918-B1F8-E5C69409FBEC';

SELECT *
FROM dbo.ITEM_NOTA_FISCAL
WHERE NotaFiscal_Id = 'F8CAE4C7-5374-4918-B1F8-E5C69409FBEC';





USE IntegraCertacon;
GO

SELECT *
FROM NOTA_FISCAL
WHERE NotaFiscal_Id = '354efa33-bf6a-4263-81d8-52925c17f5ac';

SELECT *
FROM ITEM_NOTA_FISCAL
WHERE NotaFiscal_Id = '354efa33-bf6a-4263-81d8-52925c17f5ac';








SELECT ChaveAcesso, COUNT(*) AS Quantidade
FROM NOTA_FISCAL
WHERE ChaveAcesso = '35261012345678000195550010000002921876543210'
GROUP BY ChaveAcesso;




SELECT TOP 20 *
FROM LOG_AUDITORIA
ORDER BY DataHora DESC;




SELECT TOP 30 *
FROM LOG_AUDITORIA
WHERE Acao LIKE '%USUARIO%'
   OR Acao LIKE '%NOTA_FISCAL%'
   OR Acao LIKE '%XML%'
ORDER BY DataHora DESC;




SELECT Acao, COUNT(*) AS Quantidade
FROM LOG_AUDITORIA
GROUP BY Acao
ORDER BY Acao;




USE IntegraCertacon;
GO

SELECT TOP 20
    LogAuditoria_Id,
    Usuario_Id
    Acao,
    TabelaAfetada,
    Registro_Id,
    Detalhes,
    DataHora
FROM LOG_AUDITORIA
ORDER BY DataHora DESC;



SELECT
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'LOG_AUDITORIA';



SELECT
    u.Usuario_Id,
    u.Nome,
    u.Email,
    u.Cnpj,
    COUNT(n.NotaFiscal_Id) AS QuantidadeNotas
FROM USUARIO u
INNER JOIN NOTA_FISCAL n
    ON n.Usuario_Id = u.Usuario_Id
GROUP BY
    u.Usuario_Id,
    u.Nome,
    u.Email,
    u.Cnpj
ORDER BY QuantidadeNotas DESC;



SELECT
    NotaFiscal_Id,
    Usuario_Id,
    ChaveAcesso,
    ValorTotal
FROM NOTA_FISCAL
WHERE Usuario_Id IN (
    'D47E14EF-DF9E-4BFE-BB5D-48ED4FC9A5F4',
    '2328D858-8D2D-4B0B-B538-6876C9E725D7'
)
ORDER BY Usuario_Id;



SELECT
    Perfil_Id,
    Nome,
    Ativo
FROM PERFIL
ORDER BY Nome;



UPDATE PERFIL
SET Nome = N'Analista de Reforma Tributária'
WHERE Perfil_Id = '12A101E3-635C-4245-87E2-9AFCBB22F658';




SELECT Nome, Ativo
FROM PERFIL
ORDER BY Nome;





SELECT
    p.Nome AS Perfil,
    u.Nome AS Usuario,
    u.Email,
    u.Ativo
FROM USUARIO u
INNER JOIN USUARIO_PERFIL up
    ON u.Usuario_Id = up.Usuario_Id
INNER JOIN PERFIL p
    ON up.Perfil_Id = p.Perfil_Id
ORDER BY p.Nome, u.Nome;

/* ===================== FIM: SQLQuery2.sql ===================== */


/* ==================== INÍCIO: SQLQuery3.sql ==================== */

USE IntegraCertacon;
GO

SELECT
    p.Nome AS Perfil,
    pe.Codigo AS Permissao,
    ISNULL(t.Nome, 'GERAL') AS Tema
FROM dbo.PERFIL_PERMISSAO pp

INNER JOIN dbo.PERFIL p
    ON p.Perfil_Id = pp.Perfil_Id

INNER JOIN dbo.PERMISSAO pe
    ON pe.Permissao_Id = pp.Permissao_Id

LEFT JOIN dbo.TEMA t
    ON t.Tema_Id = pp.Tema_Id

ORDER BY
    p.Nome,
    pe.Codigo,
    t.Nome;






    USE IntegraCertacon;
GO

SELECT
    n.NotaFiscal_Id,
    n.Numero,
    n.CNPJEmitente,
    n.CNPJDestinatario,
    n.ValorTotal,
    u.Nome AS UsuarioVinculado,
    u.CNPJ AS CNPJUsuario
FROM dbo.NOTA_FISCAL n
INNER JOIN dbo.USUARIO u
    ON n.Usuario_Id = u.Usuario_Id
ORDER BY n.CNPJDestinatario;

USE IntegraCertacon;
GO

SELECT
    u.Nome AS Usuario,
    u.Email,
    p.Nome AS Perfil,
    up.DataAtribuicao
FROM dbo.USUARIO u
INNER JOIN dbo.USUARIO_PERFIL up
    ON u.Usuario_Id = up.Usuario_Id
INNER JOIN dbo.PERFIL p
    ON up.Perfil_Id = p.Perfil_Id
WHERE u.Email = 'multiperfil@integra.local';






USE IntegraCertacon;
GO

SELECT
    Permissao_Id,
    Codigo,
    Nome
FROM dbo.PERMISSAO
WHERE Codigo IN (
    'artigo.ler.publico',
    'artigo.ler.exclusivo'
);





CREATE TABLE GLOSSARIO_FISCAL
(
    GlossarioFiscal_Id UNIQUEIDENTIFIER NOT NULL
        DEFAULT NEWSEQUENTIALID(),

    AutorUsuario_Id UNIQUEIDENTIFIER NOT NULL,

    Termo NVARCHAR(100) NOT NULL,

    Significado NVARCHAR(250) NOT NULL,

    Descricao NVARCHAR(MAX) NOT NULL,

    Ativo BIT NOT NULL DEFAULT 1,

    DataCriacao DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    DataAtualizacao DATETIME2 NULL,

    CONSTRAINT PK_GLOSSARIO_FISCAL
        PRIMARY KEY (GlossarioFiscal_Id),

    CONSTRAINT UQ_GLOSSARIO_FISCAL_TERMO
        UNIQUE (Termo),

    CONSTRAINT FK_GLOSSARIO_FISCAL_USUARIO
        FOREIGN KEY (AutorUsuario_Id)
        REFERENCES USUARIO (Usuario_Id)
);




IF NOT EXISTS (
    SELECT 1
    FROM PERMISSAO
    WHERE Codigo = 'glossario.gerenciar'
)
BEGIN
    INSERT INTO PERMISSAO
    (
        Permissao_Id,
        Codigo,
        Nome,
        Descricao
    )
    VALUES
    (
        NEWID(),
        'glossario.gerenciar',
        'Gerenciar Glossário Fiscal',
        'Permite cadastrar, editar, ativar e desativar termos do glossário fiscal.'
    );
END;







SELECT
    P.Nome AS Perfil,
    PM.Codigo AS Permissao,
    PM.Nome AS NomePermissao,
    PP.Tema_Id
FROM PERFIL_PERMISSAO PP
INNER JOIN PERFIL P
    ON P.Perfil_Id = PP.Perfil_Id
INNER JOIN PERMISSAO PM
    ON PM.Permissao_Id = PP.Permissao_Id
WHERE PM.Codigo = 'glossario.gerenciar';




USE IntegraCertacon;
GO

DECLARE @AutorId UNIQUEIDENTIFIER;

SELECT TOP 1 @AutorId = U.Usuario_Id
FROM USUARIO U
INNER JOIN USUARIO_PERFIL UP
    ON UP.Usuario_Id = U.Usuario_Id
INNER JOIN PERFIL P
    ON P.Perfil_Id = UP.Perfil_Id
WHERE P.Nome = N'Coordenador Fiscal'
    AND U.Ativo = 1
    AND P.Ativo = 1
ORDER BY U.DataCriacao, U.Usuario_Id;


INSERT INTO GLOSSARIO_FISCAL
(
    GlossarioFiscal_Id,
    AutorUsuario_Id,
    Termo,
    Significado,
    Descricao,
    Ativo,
    DataCriacao
)
SELECT
    NEWID(),
    @AutorId,
    T.Termo,
    T.Significado,
    T.Descricao,
    1,
    SYSUTCDATETIME()
FROM
(
    VALUES

    (
        N'CFOP',
        N'Código Fiscal de Operações e Prestações',
        N'Código utilizado para identificar a natureza das operações de circulação de mercadorias e das prestações de serviços.'
    ),

    (
        N'CST',
        N'Código de Situação Tributária',
        N'Código que identifica o tratamento tributário aplicado a uma mercadoria, operação ou prestação de serviço.'
    ),

    (
        N'NCM',
        N'Nomenclatura Comum do Mercosul',
        N'Código de oito dígitos utilizado para classificar mercadorias e auxiliar na identificação de seu tratamento tributário.'
    ),

    (
        N'NF-e',
        N'Nota Fiscal Eletrônica',
        N'Documento fiscal digital utilizado para registrar operações, principalmente de circulação de mercadorias.'
    ),

    (
        N'NFC-e',
        N'Nota Fiscal de Consumidor Eletrônica',
        N'Documento fiscal eletrônico utilizado principalmente nas vendas realizadas ao consumidor final.'
    ),

    (
        N'NFS-e',
        N'Nota Fiscal de Serviço Eletrônica',
        N'Documento eletrônico que registra operações de prestação de serviços.'
    ),

    (
        N'XML',
        N'Extensible Markup Language',
        N'Formato estruturado de arquivo utilizado para representar e transmitir os dados dos documentos fiscais eletrônicos.'
    ),

    (
        N'DANFE',
        N'Documento Auxiliar da Nota Fiscal Eletrônica',
        N'Representação auxiliar da NF-e que facilita a consulta de seus dados e acompanha a circulação das mercadorias quando exigido.'
    ),

    (
        N'Chave de acesso',
        N'Identificador de Documento Fiscal Eletrônico',
        N'Sequência de 44 posições que identifica uma NF-e ou NFC-e e permite sua consulta nos sistemas autorizados.'
    ),

    (
        N'CNPJ',
        N'Cadastro Nacional da Pessoa Jurídica',
        N'Identificador cadastral de pessoas jurídicas e outras entidades perante a Receita Federal. Possui 14 posições nos formatos numérico e alfanumérico.'
    ),

    (
        N'CPF',
        N'Cadastro de Pessoas Físicas',
        N'Identificador cadastral utilizado pela Receita Federal para individualizar pessoas físicas.'
    ),

    (
        N'ICMS',
        N'Imposto sobre Circulação de Mercadorias e Serviços',
        N'Imposto estadual incidente sobre operações com mercadorias e determinadas prestações de transporte e comunicação.'
    ),

    (
        N'ISS',
        N'Imposto sobre Serviços',
        N'Imposto de competência municipal e do Distrito Federal incidente sobre os serviços definidos na legislação.'
    ),

    (
        N'IPI',
        N'Imposto sobre Produtos Industrializados',
        N'Imposto federal incidente sobre produtos industrializados nas hipóteses previstas na legislação.'
    ),

    (
        N'PIS',
        N'Programa de Integração Social',
        N'Programa relacionado à contribuição social conhecida como PIS, utilizada no financiamento de finalidades sociais previstas em lei.'
    ),

    (
        N'COFINS',
        N'Contribuição para o Financiamento da Seguridade Social',
        N'Contribuição federal destinada ao financiamento da seguridade social.'
    ),

    (
        N'IBS',
        N'Imposto sobre Bens e Serviços',
        N'Tributo sobre o consumo instituído pela Reforma Tributária, de competência compartilhada entre estados, municípios e Distrito Federal.'
    ),

    (
        N'CBS',
        N'Contribuição sobre Bens e Serviços',
        N'Contribuição federal sobre o consumo instituída pela Reforma Tributária.'
    ),

    (
        N'IS',
        N'Imposto Seletivo',
        N'Imposto federal incidente sobre determinados bens e serviços considerados prejudiciais à saúde ou ao meio ambiente, conforme a legislação.'
    ),

    (
        N'IVA',
        N'Imposto sobre Valor Agregado',
        N'Modelo de tributação do consumo que busca tributar o valor agregado nas etapas da cadeia econômica. No Brasil, IBS e CBS compõem o modelo de IVA dual.'
    ),

    (
        N'SPED',
        N'Sistema Público de Escrituração Digital',
        N'Sistema que integra e digitaliza informações relacionadas às escriturações contábeis e fiscais.'
    ),

    (
        N'EFD',
        N'Escrituração Fiscal Digital',
        N'Escrituração eletrônica utilizada para registrar informações fiscais exigidas pelas administrações tributárias.'
    ),

    (
        N'EFD-Contribuições',
        N'Escrituração Fiscal Digital das Contribuições',
        N'Módulo do SPED destinado à escrituração de informações relacionadas principalmente às contribuições PIS/Pasep e Cofins.'
    ),

    (
        N'ECD',
        N'Escrituração Contábil Digital',
        N'Módulo do SPED destinado à entrega eletrônica de livros e registros contábeis.'
    ),

    (
        N'ECF',
        N'Escrituração Contábil Fiscal',
        N'Obrigação acessória que reúne informações relacionadas principalmente à apuração do IRPJ e da CSLL.'
    ),

    (
        N'SEFAZ',
        N'Secretaria da Fazenda',
        N'Órgão da administração pública responsável por atividades como arrecadação, fiscalização e administração tributária, conforme sua competência.'
    ),

    (
        N'Alíquota',
        N'Percentual ou Valor Aplicado na Tributação',
        N'Percentual ou valor específico utilizado no cálculo de um tributo, conforme as regras aplicáveis.'
    ),

    (
        N'Base de cálculo',
        N'Grandeza Utilizada para Calcular um Tributo',
        N'Valor ou outra grandeza definida pela legislação sobre a qual se aplica a alíquota para determinar o tributo devido.'
    ),

    (
        N'Cashback tributário',
        N'Devolução Personalizada de Tributos',
        N'Mecanismo de devolução de parte dos tributos sobre o consumo às famílias de baixa renda que atendam aos critérios legais.'
    ),

    (
        N'Simples Nacional',
        N'Regime Especial Unificado de Arrecadação',
        N'Regime tributário destinado às microempresas e empresas de pequeno porte que atendam aos requisitos legais.'
    )

) AS T (Termo, Significado, Descricao)

WHERE NOT EXISTS
(
    SELECT 1
    FROM GLOSSARIO_FISCAL G
    WHERE UPPER(G.Termo) = UPPER(T.Termo)
);

PRINT 'Termos fiscais iniciais cadastrados com sucesso.';
GO

DECLARE @PerfilClienteId UNIQUEIDENTIFIER;

SELECT @PerfilClienteId = Perfil_Id
FROM dbo.PERFIL
WHERE Nome = N'Cliente'
  AND Ativo = 1;

IF @PerfilClienteId IS NULL
BEGIN
    THROW 50001, 'Perfil Cliente não encontrado ou inativo.', 1;
END;

INSERT INTO dbo.PERFIL_PERMISSAO
(
    PerfilPermissao_Id,
    Perfil_Id,
    Permissao_Id,
    Tema_Id
)
SELECT
    NEWID(),
    @PerfilClienteId,
    P.Permissao_Id,
    NULL
FROM dbo.PERMISSAO P
WHERE P.Codigo IN
(
    'favorito.gerenciar.proprios',
    'historico.leitura.gerenciar.proprio'
)
AND P.Ativo = 1
AND NOT EXISTS
(
    SELECT 1
    FROM dbo.PERFIL_PERMISSAO PP
    WHERE PP.Perfil_Id = @PerfilClienteId
      AND PP.Permissao_Id = P.Permissao_Id
      AND PP.Tema_Id IS NULL
);




IF NOT EXISTS
(
    SELECT 1
    FROM dbo.PERMISSAO
    WHERE Codigo = 'agenda.ler'
)
BEGIN

    INSERT INTO dbo.PERMISSAO
    (
        Permissao_Id,
        Codigo,
        Nome,
        Descricao
    )
    VALUES
    (
        NEWID(),
        'agenda.ler',
        N'Consultar Agenda Fiscal',
        N'Permite consultar o calendário e os prazos das obrigações fiscais.'
    );

END;


IF NOT EXISTS
(
    SELECT 1
    FROM dbo.PERMISSAO
    WHERE Codigo = 'agenda.gerenciar'
)
BEGIN

    INSERT INTO dbo.PERMISSAO
    (
        Permissao_Id,
        Codigo,
        Nome,
        Descricao
    )
    VALUES
    (
        NEWID(),
        'agenda.gerenciar',
        N'Gerenciar Agenda Fiscal',
        N'Permite cadastrar, editar, cancelar e reativar obrigações fiscais.'
    );

END;






INSERT INTO dbo.PERFIL_PERMISSAO
(
    PerfilPermissao_Id,
    Perfil_Id,
    Permissao_Id,
    Tema_Id
)
SELECT
    NEWID(),
    P.Perfil_Id,
    PM.Permissao_Id,
    NULL

FROM dbo.PERFIL P

CROSS JOIN dbo.PERMISSAO PM

WHERE P.Ativo = 1

  AND PM.Ativo = 1

  AND
  (
      (
          PM.Codigo = 'simulador.calcular'

          AND P.Nome IN
          (
              N'Administrador',
              N'Coordenador Fiscal',
              N'Analista SPED',
              N'Analista de Documentos Fiscais',
              N'Analista de Reforma Tributária',
              N'Cliente'
          )
      )

      OR

      (
          PM.Codigo = 'simulador.gerenciar'

          AND P.Nome = N'Coordenador Fiscal'
      )
  )

  AND NOT EXISTS
  (
      SELECT 1

      FROM dbo.PERFIL_PERMISSAO PP

      WHERE PP.Perfil_Id = P.Perfil_Id

        AND PP.Permissao_Id = PM.Permissao_Id

        AND PP.Tema_Id IS NULL
  );

















  SELECT
    P.Nome AS Perfil,
    PM.Codigo AS Permissao,
    PM.Nome AS NomePermissao,
    PM.Ativo,
    PP.Tema_Id

FROM dbo.PERFIL_PERMISSAO PP

INNER JOIN dbo.PERFIL P
    ON P.Perfil_Id = PP.Perfil_Id

INNER JOIN dbo.PERMISSAO PM
    ON PM.Permissao_Id = PP.Permissao_Id

WHERE PM.Codigo IN
(
    'simulador.calcular',
    'simulador.gerenciar'
)

ORDER BY P.Nome, PM.Codigo;

























IF OBJECT_ID('dbo.RESUMO_INTELIGENTE', 'U') IS NULL
BEGIN

    CREATE TABLE dbo.RESUMO_INTELIGENTE
    (
        ResumoInteligente_Id UNIQUEIDENTIFIER NOT NULL
            DEFAULT NEWSEQUENTIALID(),

        Artigo_Id UNIQUEIDENTIFIER NOT NULL,

        Resumo NVARCHAR(MAX) NOT NULL,

        HashConteudo CHAR(64) NOT NULL,

        Provedor NVARCHAR(50) NOT NULL,

        Modelo NVARCHAR(100) NOT NULL,

        VersaoPrompt NVARCHAR(30) NOT NULL,

        DataGeracao DATETIME2 NOT NULL
            DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_RESUMO_INTELIGENTE
            PRIMARY KEY (ResumoInteligente_Id),

        CONSTRAINT FK_RESUMO_INTELIGENTE_ARTIGO
            FOREIGN KEY (Artigo_Id)
            REFERENCES dbo.ARTIGO (Artigo_Id),

        CONSTRAINT UQ_RESUMO_INTELIGENTE_ARTIGO
            UNIQUE (Artigo_Id),

        CONSTRAINT CK_RESUMO_INTELIGENTE_RESUMO
            CHECK (LEN(LTRIM(RTRIM(Resumo))) > 0)
    );

    PRINT 'Tabela RESUMO_INTELIGENTE criada com sucesso.';

END
ELSE
BEGIN

    PRINT 'A tabela RESUMO_INTELIGENTE já existe.';

END;











IF OBJECT_ID(
    'dbo.USO_INTELIGENCIA_ARTIFICIAL', 'U'
) IS NULL
BEGIN

    CREATE TABLE dbo.USO_INTELIGENCIA_ARTIFICIAL
    (
        UsoInteligenciaArtificial_Id UNIQUEIDENTIFIER NOT NULL
            DEFAULT NEWSEQUENTIALID(),

        Usuario_Id UNIQUEIDENTIFIER NOT NULL,

        DataReferencia DATE NOT NULL,

        QuantidadeResumos INT NOT NULL
            DEFAULT 0,

        QuantidadePerguntas INT NOT NULL
            DEFAULT 0,

        DataUltimaConsulta DATETIME2 NOT NULL
            DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_USO_INTELIGENCIA_ARTIFICIAL
            PRIMARY KEY (
                UsoInteligenciaArtificial_Id
            ),

        CONSTRAINT FK_USO_IA_USUARIO
            FOREIGN KEY (Usuario_Id)
            REFERENCES dbo.USUARIO (Usuario_Id),

        CONSTRAINT UQ_USO_IA_USUARIO_DATA
            UNIQUE (
                Usuario_Id,
                DataReferencia
            ),

        CONSTRAINT CK_USO_IA_QUANTIDADE_RESUMOS
            CHECK (QuantidadeResumos >= 0),

        CONSTRAINT CK_USO_IA_QUANTIDADE_PERGUNTAS
            CHECK (QuantidadePerguntas >= 0)
    );

    PRINT 'Tabela USO_INTELIGENCIA_ARTIFICIAL criada com sucesso.';

END
ELSE
BEGIN

    PRINT 'A tabela USO_INTELIGENCIA_ARTIFICIAL já existe.';

END;








IF NOT EXISTS
(
    SELECT 1
    FROM dbo.PERMISSAO
    WHERE Codigo = 'ia.resumir.artigo'
)
BEGIN

    INSERT INTO dbo.PERMISSAO
    (
        Permissao_Id,
        Codigo,
        Nome,
        Descricao
    )
    VALUES
    (
        NEWID(),
        'ia.resumir.artigo',
        N'Resumir Artigos com IA',
        N'Permite gerar e consultar resumos inteligentes de artigos autorizados.'
    );

END;


IF NOT EXISTS
(
    SELECT 1
    FROM dbo.PERMISSAO
    WHERE Codigo = 'ia.consultar'
)
BEGIN

    INSERT INTO dbo.PERMISSAO
    (
        Permissao_Id,
        Codigo,
        Nome,
        Descricao
    )
    VALUES
    (
        NEWID(),
        'ia.consultar',
        N'Utilizar Assistente Fiscal IA',
        N'Permite realizar perguntas ao assistente de inteligência artificial.'
    );

END;




INSERT INTO dbo.PERFIL_PERMISSAO
(
    PerfilPermissao_Id,
    Perfil_Id,
    Permissao_Id,
    Tema_Id
)
SELECT
    NEWID(),
    P.Perfil_Id,
    PM.Permissao_Id,
    NULL

FROM dbo.PERFIL P

CROSS JOIN dbo.PERMISSAO PM

WHERE P.Ativo = 1

    AND PM.Ativo = 1

    AND P.Nome IN
    (
        N'Administrador',
        N'Coordenador Fiscal',
        N'Analista SPED',
        N'Analista de Documentos Fiscais',
        N'Analista de Reforma Tributária',
        N'Cliente'
    )

    AND PM.Codigo IN
    (
        'ia.resumir.artigo',
        'ia.consultar'
    )

    AND NOT EXISTS
    (
        SELECT 1

        FROM dbo.PERFIL_PERMISSAO PP

        WHERE PP.Perfil_Id = P.Perfil_Id

          AND PP.Permissao_Id = PM.Permissao_Id

          AND PP.Tema_Id IS NULL
    );




SELECT
    P.Nome AS Perfil,
    PM.Codigo AS Permissao,
    PM.Nome AS NomePermissao,
    PM.Ativo,
    PP.Tema_Id

FROM dbo.PERFIL_PERMISSAO PP

INNER JOIN dbo.PERFIL P
    ON P.Perfil_Id = PP.Perfil_Id

INNER JOIN dbo.PERMISSAO PM
    ON PM.Permissao_Id = PP.Permissao_Id

WHERE PM.Codigo IN
(
    'ia.resumir.artigo',
    'ia.consultar'
)

ORDER BY
    P.Nome,
    PM.Codigo;







    SELECT
    A.Artigo_Id,
    A.Titulo,
    T.Nome AS Tema,
    A.Status,
    A.Visibilidade,
    A.DataPublicacao

FROM dbo.ARTIGO A

INNER JOIN dbo.TEMA T
    ON T.Tema_Id = A.Tema_Id

WHERE A.Status = 'PUBLICADO'

    AND A.Visibilidade = 'PUBLICO'

ORDER BY A.DataPublicacao DESC;




SELECT
    A.Artigo_Id,
    A.Titulo,
    A.Resumo,
    A.Conteudo,
    T.Nome AS Tema,
    A.Status,
    A.Visibilidade
FROM dbo.ARTIGO A

INNER JOIN dbo.TEMA T
    ON T.Tema_Id = A.Tema_Id

WHERE A.Status = 'PUBLICADO'
    AND A.Visibilidade = 'PUBLICO'

ORDER BY A.DataPublicacao DESC;



SELECT
    P.Nome AS Perfil,
    PM.Codigo AS Permissao,
    PM.Nome AS NomePermissao,
    PM.Ativo,
    PP.Tema_Id

FROM dbo.PERFIL_PERMISSAO PP

INNER JOIN dbo.PERFIL P
    ON P.Perfil_Id = PP.Perfil_Id

INNER JOIN dbo.PERMISSAO PM
    ON PM.Permissao_Id = PP.Permissao_Id

WHERE PM.Codigo IN
(
    'ia.consultar',
    'ia.resumir.artigo',
    'ia.gerenciar.artigos'
)

ORDER BY P.Nome, PM.Codigo;




SELECT
    A.Artigo_Id,
    A.Titulo,
    A.Status,
    A.Visibilidade,
    A.AutorizadoIA,
    A.HashAutorizacaoIA,
    U.Nome AS Autorizador,
    A.DataAutorizacaoIA,
    A.DataRevogacaoIA

FROM dbo.ARTIGO A

LEFT JOIN dbo.USUARIO U
    ON U.Usuario_Id = A.AutorizadorIA_Id

ORDER BY
    A.AutorizadoIA DESC,
    A.DataAutorizacaoIA DESC;





SELECT
    R.ResumoInteligente_Id,
    R.Artigo_Id,
    A.Titulo,
    R.Resumo,
    R.HashConteudo,
    R.Provedor,
    R.Modelo,
    R.VersaoPrompt,
    R.DataGeracao
FROM dbo.RESUMO_INTELIGENTE R
INNER JOIN dbo.ARTIGO A
    ON A.Artigo_Id = R.Artigo_Id;



    DECLARE @ArtigoId UNIQUEIDENTIFIER =
    'B512193B-FB45-407C-8BF1-395FA9FEC8AA';

-- 1. VERIFICAR REVOGAÇÃO AUTOMÁTICA

SELECT
    Artigo_Id,
    Titulo,
    Status,
    Visibilidade,
    AutorizadoIA,
    HashAutorizacaoIA,
    DataAutorizacaoIA,
    DataRevogacaoIA
FROM dbo.ARTIGO
WHERE Artigo_Id = @ArtigoId;

-- 2. VERIFICAR EXCLUSÃO DO CACHE

SELECT *
FROM dbo.RESUMO_INTELIGENTE
WHERE Artigo_Id = @ArtigoId;

-- 3. VERIFICAR AUDITORIA

SELECT *
FROM dbo.LOG_AUDITORIA
WHERE Registro_Id = @ArtigoId
ORDER BY DataHora DESC;



DECLARE @ArtigoId UNIQUEIDENTIFIER =
    '2C19ADC9-6089-4442-A0E7-E3849AB22467';

-- AUTORIZAÇÃO

SELECT
    Titulo,
    Status,
    AutorizadoIA,
    HashAutorizacaoIA,
    DataAutorizacaoIA,
    DataRevogacaoIA
FROM dbo.ARTIGO
WHERE Artigo_Id = @ArtigoId;

-- CACHE

SELECT *
FROM dbo.RESUMO_INTELIGENTE
WHERE Artigo_Id = @ArtigoId;

-- AUDITORIA

SELECT
    Acao,
    Detalhes,
    DataHora
FROM dbo.LOG_AUDITORIA
WHERE Registro_Id = @ArtigoId
ORDER BY DataHora DESC;
















DECLARE @ArtigoId UNIQUEIDENTIFIER =
    '2C19ADC9-6089-4442-A0E7-E3849AB22467';

-- AUTORIZAÇÃO

SELECT
    Titulo,
    Status,
    AutorizadoIA,
    HashAutorizacaoIA,
    DataAutorizacaoIA,
    DataRevogacaoIA
FROM dbo.ARTIGO
WHERE Artigo_Id = @ArtigoId;

-- CACHE

SELECT *
FROM dbo.RESUMO_INTELIGENTE
WHERE Artigo_Id = @ArtigoId;

-- AUDITORIA

SELECT
    Acao,
    Detalhes,
    DataHora
FROM dbo.LOG_AUDITORIA
WHERE Registro_Id = @ArtigoId
ORDER BY DataHora DESC;

/* ===================== FIM: SQLQuery3.sql ===================== */
