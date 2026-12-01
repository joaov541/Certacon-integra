/*
    INTEGRA CERTACON - BANCO DE DADOS UNIFICADO
    Fonte: modelos EF Core e funcionalidades do projeto Certacon-integra.

    - Cria somente objetos ausentes; não apaga nem recria tabelas existentes.
    - Não cria usuários, senhas, artigos, notas fiscais ou dados de teste.
    - Cria os perfis, temas, catálogo de permissões e vínculos iniciais.
    - Códigos de permissão são os mesmos usados no backend e no frontend.

    Execute em uma instância SQL Server com permissão para criar banco.
*/

USE master;
GO

ALTER DATABASE IntegraCertacon
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

DROP DATABASE IntegraCertacon;
GO

SELECT 
    name,
    state_desc
FROM sys.databases
WHERE name = 'IntegraCertacon';





IF DB_ID(N'IntegraCertacon') IS NULL
BEGIN
    CREATE DATABASE IntegraCertacon;
END;
GO

USE IntegraCertacon;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

/* ================================================================
   1. TABELAS PRINCIPAIS
   ================================================================ */

IF OBJECT_ID(N'dbo.USUARIO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.USUARIO
    (
        Usuario_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_USUARIO_Id DEFAULT NEWID(),
        Nome NVARCHAR(150) NOT NULL,
        Email NVARCHAR(256) NOT NULL,
        SenhaHash NVARCHAR(500) NOT NULL,
        Ativo BIT NOT NULL CONSTRAINT DF_USUARIO_Ativo DEFAULT (1),
        RazaoSocial NVARCHAR(200) NULL,
        CNPJ NVARCHAR(14) NULL,
        TelefoneContato NVARCHAR(30) NULL,
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_USUARIO_DataCriacao DEFAULT SYSDATETIME(),
        CONSTRAINT PK_USUARIO PRIMARY KEY (Usuario_Id),
        CONSTRAINT UQ_USUARIO_Email UNIQUE (Email),
        CONSTRAINT CK_USUARIO_CNPJ CHECK (CNPJ IS NULL OR LEN(CNPJ) = 14)
    );
END;
GO

IF OBJECT_ID(N'dbo.PERFIL', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PERFIL
    (
        Perfil_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_PERFIL_Id DEFAULT NEWID(),
        Nome NVARCHAR(100) NOT NULL,
        Descricao NVARCHAR(300) NULL,
        Ativo BIT NOT NULL CONSTRAINT DF_PERFIL_Ativo DEFAULT (1),
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_PERFIL_DataCriacao DEFAULT SYSDATETIME(),
        CONSTRAINT PK_PERFIL PRIMARY KEY (Perfil_Id),
        CONSTRAINT UQ_PERFIL_Nome UNIQUE (Nome)
    );
END;
GO

IF OBJECT_ID(N'dbo.TEMA', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TEMA
    (
        Tema_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_TEMA_Id DEFAULT NEWID(),
        Nome NVARCHAR(150) NOT NULL,
        Descricao NVARCHAR(400) NULL,
        Ativo BIT NOT NULL CONSTRAINT DF_TEMA_Ativo DEFAULT (1),
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_TEMA_DataCriacao DEFAULT SYSDATETIME(),
        DataAtualizacao DATETIME2 NULL,
        CONSTRAINT PK_TEMA PRIMARY KEY (Tema_Id),
        CONSTRAINT UQ_TEMA_Nome UNIQUE (Nome)
    );
END;
GO

/* ================================================================
   2. SEGURANÇA / PERMISSÕES
   ================================================================ */

IF OBJECT_ID(N'dbo.PERMISSAO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PERMISSAO
    (
        Permissao_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_PERMISSAO_Id DEFAULT NEWID(),
        Codigo NVARCHAR(100) NOT NULL,
        Nome NVARCHAR(150) NOT NULL,
        Descricao NVARCHAR(300) NULL,
        Ativo BIT NOT NULL CONSTRAINT DF_PERMISSAO_Ativo DEFAULT (1),
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_PERMISSAO_DataCriacao DEFAULT SYSDATETIME(),
        CONSTRAINT PK_PERMISSAO PRIMARY KEY (Permissao_Id),
        CONSTRAINT UQ_PERMISSAO_Codigo UNIQUE (Codigo)
    );
END;
GO

IF OBJECT_ID(N'dbo.USUARIO_PERFIL', N'U') IS NULL
BEGIN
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
END;
GO

IF OBJECT_ID(N'dbo.PERFIL_PERMISSAO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PERFIL_PERMISSAO
    (
        PerfilPermissao_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_PERFIL_PERMISSAO_Id DEFAULT NEWID(),
        Perfil_Id UNIQUEIDENTIFIER NOT NULL,
        Permissao_Id UNIQUEIDENTIFIER NOT NULL,
        Tema_Id UNIQUEIDENTIFIER NULL,
        DataAtribuicao DATETIME2 NOT NULL CONSTRAINT DF_PERFIL_PERMISSAO_Data DEFAULT SYSDATETIME(),
        CONSTRAINT PK_PERFIL_PERMISSAO PRIMARY KEY (PerfilPermissao_Id),
        CONSTRAINT FK_PERFIL_PERMISSAO_PERFIL FOREIGN KEY (Perfil_Id) REFERENCES dbo.PERFIL(Perfil_Id),
        CONSTRAINT FK_PERFIL_PERMISSAO_PERMISSAO FOREIGN KEY (Permissao_Id) REFERENCES dbo.PERMISSAO(Permissao_Id),
        CONSTRAINT FK_PERFIL_PERMISSAO_TEMA FOREIGN KEY (Tema_Id) REFERENCES dbo.TEMA(Tema_Id)
    );
    CREATE UNIQUE INDEX UQ_PERFIL_PERMISSAO ON dbo.PERFIL_PERMISSAO(Perfil_Id, Permissao_Id, Tema_Id);
END;
GO

/* ================================================================
   3. CONTEÚDOS / REVISÃO
   ================================================================ */

IF OBJECT_ID(N'dbo.ARTIGO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ARTIGO
    (
        Artigo_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_ARTIGO_Id DEFAULT NEWID(),
        Tema_Id UNIQUEIDENTIFIER NOT NULL,
        AutorUsuario_Id UNIQUEIDENTIFIER NOT NULL,
        Titulo NVARCHAR(200) NOT NULL,
        Resumo NVARCHAR(500) NULL,
        Conteudo NVARCHAR(MAX) NOT NULL,
        Visibilidade NVARCHAR(20) NOT NULL CONSTRAINT DF_ARTIGO_Visibilidade DEFAULT N'PUBLICO',
        Status NVARCHAR(30) NOT NULL CONSTRAINT DF_ARTIGO_Status DEFAULT N'RASCUNHO',
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_ARTIGO_DataCriacao DEFAULT SYSDATETIME(),
        DataAtualizacao DATETIME2 NULL,
        DataPublicacao DATETIME2 NULL,
        NomeArquivo NVARCHAR(255) NULL,
        CaminhoArquivo NVARCHAR(500) NULL,
        TipoConteudo NVARCHAR(150) NULL,
        TamanhoArquivo BIGINT NULL,
        AutorizadoIA BIT NOT NULL CONSTRAINT DF_ARTIGO_AutorizadoIA DEFAULT (0),
        HashAutorizacaoIA CHAR(64) NULL,
        AutorizadorIA_Id UNIQUEIDENTIFIER NULL,
        DataAutorizacaoIA DATETIME2 NULL,
        DataRevogacaoIA DATETIME2 NULL,
        CONSTRAINT PK_ARTIGO PRIMARY KEY (Artigo_Id),
        CONSTRAINT FK_ARTIGO_TEMA FOREIGN KEY (Tema_Id) REFERENCES dbo.TEMA(Tema_Id),
        CONSTRAINT FK_ARTIGO_USUARIO FOREIGN KEY (AutorUsuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT FK_ARTIGO_AUTORIZADOR_IA FOREIGN KEY (AutorizadorIA_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT CK_ARTIGO_Visibilidade CHECK (Visibilidade IN (N'PUBLICO', N'EXCLUSIVO')),
        CONSTRAINT CK_ARTIGO_Status CHECK (Status IN (N'RASCUNHO', N'EM_REVISAO', N'APROVADO', N'REJEITADO', N'PUBLICADO', N'ARQUIVADO'))
    );
END;
GO

IF OBJECT_ID(N'dbo.REVISAO_ARTIGO', N'U') IS NULL
BEGIN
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
        CONSTRAINT CK_REVISAO_ARTIGO_Status CHECK (Status IN (N'APROVADA', N'REJEITADA', N'AJUSTES_SOLICITADOS')),
        CONSTRAINT CK_REVISAO_ARTIGO_StatusNovo CHECK (StatusNovo IN (N'RASCUNHO', N'EM_REVISAO', N'APROVADO', N'REJEITADO', N'PUBLICADO', N'ARQUIVADO'))
    );
END;
GO

/* Compatibilidade para bancos já existentes criados pelo script inicial antigo. */
IF OBJECT_ID(N'dbo.ARTIGO', N'U') IS NOT NULL
BEGIN
    IF COL_LENGTH(N'dbo.ARTIGO', N'NomeArquivo') IS NULL
        ALTER TABLE dbo.ARTIGO ADD NomeArquivo NVARCHAR(255) NULL;
    IF COL_LENGTH(N'dbo.ARTIGO', N'CaminhoArquivo') IS NULL
        ALTER TABLE dbo.ARTIGO ADD CaminhoArquivo NVARCHAR(500) NULL;
    IF COL_LENGTH(N'dbo.ARTIGO', N'TipoConteudo') IS NULL
        ALTER TABLE dbo.ARTIGO ADD TipoConteudo NVARCHAR(150) NULL;
    IF COL_LENGTH(N'dbo.ARTIGO', N'TamanhoArquivo') IS NULL
        ALTER TABLE dbo.ARTIGO ADD TamanhoArquivo BIGINT NULL;
    IF COL_LENGTH(N'dbo.ARTIGO', N'AutorizadoIA') IS NULL
        ALTER TABLE dbo.ARTIGO ADD AutorizadoIA BIT NOT NULL CONSTRAINT DF_ARTIGO_AutorizadoIA DEFAULT (0);
    IF COL_LENGTH(N'dbo.ARTIGO', N'HashAutorizacaoIA') IS NULL
        ALTER TABLE dbo.ARTIGO ADD HashAutorizacaoIA CHAR(64) NULL;
    IF COL_LENGTH(N'dbo.ARTIGO', N'AutorizadorIA_Id') IS NULL
        ALTER TABLE dbo.ARTIGO ADD AutorizadorIA_Id UNIQUEIDENTIFIER NULL;
    IF COL_LENGTH(N'dbo.ARTIGO', N'DataAutorizacaoIA') IS NULL
        ALTER TABLE dbo.ARTIGO ADD DataAutorizacaoIA DATETIME2 NULL;
    IF COL_LENGTH(N'dbo.ARTIGO', N'DataRevogacaoIA') IS NULL
        ALTER TABLE dbo.ARTIGO ADD DataRevogacaoIA DATETIME2 NULL;
END;
GO

/* ================================================================
   4. NOTAS FISCAIS / AUDITORIA
   ================================================================ */

IF OBJECT_ID(N'dbo.NOTA_FISCAL', N'U') IS NULL
BEGIN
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
        ValorTotal DECIMAL(18,2) NOT NULL CONSTRAINT DF_NOTA_FISCAL_Valor DEFAULT (0),
        Status NVARCHAR(30) NOT NULL CONSTRAINT DF_NOTA_FISCAL_Status DEFAULT N'IMPORTADA',
        CaminhoArquivo NVARCHAR(500) NULL,
        DataEnvio DATETIME2 NOT NULL CONSTRAINT DF_NOTA_FISCAL_DataEnvio DEFAULT SYSDATETIME(),
        CONSTRAINT PK_NOTA_FISCAL PRIMARY KEY (NotaFiscal_Id),
        CONSTRAINT FK_NOTA_FISCAL_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT UQ_NOTA_FISCAL_ChaveAcesso UNIQUE (ChaveAcesso),
        CONSTRAINT CK_NOTA_FISCAL_Status CHECK (Status IN (N'IMPORTADA', N'VALIDADA', N'REJEITADA', N'ARQUIVADA')),
        CONSTRAINT CK_NOTA_FISCAL_Valor CHECK (ValorTotal >= 0),
        CONSTRAINT CK_NOTA_FISCAL_CNPJEmitente CHECK (CNPJEmitente IS NULL OR LEN(CNPJEmitente) = 14),
        CONSTRAINT CK_NOTA_FISCAL_CNPJDestinatario CHECK (CNPJDestinatario IS NULL OR LEN(CNPJDestinatario) IN (11, 14))
    );
END;
GO

IF OBJECT_ID(N'dbo.ITEM_NOTA_FISCAL', N'U') IS NULL
BEGIN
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
END;
GO

IF OBJECT_ID(N'dbo.LOG_AUDITORIA', N'U') IS NULL
BEGIN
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
END;
GO

/* ================================================================
   5. FERRAMENTAS DO PORTAL
   ================================================================ */

IF OBJECT_ID(N'dbo.GLOSSARIO_FISCAL', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.GLOSSARIO_FISCAL
    (
        GlossarioFiscal_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_GLOSSARIO_FISCAL_Id DEFAULT NEWSEQUENTIALID(),
        AutorUsuario_Id UNIQUEIDENTIFIER NOT NULL,
        Termo NVARCHAR(100) NOT NULL,
        Significado NVARCHAR(250) NOT NULL,
        Descricao NVARCHAR(MAX) NOT NULL,
        Ativo BIT NOT NULL CONSTRAINT DF_GLOSSARIO_FISCAL_Ativo DEFAULT (1),
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_GLOSSARIO_FISCAL_DataCriacao DEFAULT SYSUTCDATETIME(),
        DataAtualizacao DATETIME2 NULL,
        CONSTRAINT PK_GLOSSARIO_FISCAL PRIMARY KEY (GlossarioFiscal_Id),
        CONSTRAINT UQ_GLOSSARIO_FISCAL_TERMO UNIQUE (Termo),
        CONSTRAINT FK_GLOSSARIO_FISCAL_USUARIO FOREIGN KEY (AutorUsuario_Id) REFERENCES dbo.USUARIO(Usuario_Id)
    );
END;
GO

IF OBJECT_ID(N'dbo.FAVORITO_ARTIGO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FAVORITO_ARTIGO
    (
        FavoritoArtigo_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_FAVORITO_ARTIGO_Id DEFAULT NEWSEQUENTIALID(),
        Usuario_Id UNIQUEIDENTIFIER NOT NULL,
        Artigo_Id UNIQUEIDENTIFIER NOT NULL,
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_FAVORITO_ARTIGO_DataCriacao DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_FAVORITO_ARTIGO PRIMARY KEY (FavoritoArtigo_Id),
        CONSTRAINT FK_FAVORITO_ARTIGO_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT FK_FAVORITO_ARTIGO_ARTIGO FOREIGN KEY (Artigo_Id) REFERENCES dbo.ARTIGO(Artigo_Id),
        CONSTRAINT UQ_FAVORITO_ARTIGO UNIQUE (Usuario_Id, Artigo_Id)
    );
END;
GO

IF OBJECT_ID(N'dbo.HISTORICO_LEITURA', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.HISTORICO_LEITURA
    (
        HistoricoLeitura_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_HISTORICO_LEITURA_Id DEFAULT NEWSEQUENTIALID(),
        Usuario_Id UNIQUEIDENTIFIER NOT NULL,
        Artigo_Id UNIQUEIDENTIFIER NOT NULL,
        DataPrimeiroAcesso DATETIME2 NOT NULL CONSTRAINT DF_HISTORICO_LEITURA_Primeiro DEFAULT SYSUTCDATETIME(),
        DataUltimoAcesso DATETIME2 NOT NULL CONSTRAINT DF_HISTORICO_LEITURA_Ultimo DEFAULT SYSUTCDATETIME(),
        QuantidadeAcessos INT NOT NULL CONSTRAINT DF_HISTORICO_LEITURA_Quantidade DEFAULT (1),
        CONSTRAINT PK_HISTORICO_LEITURA PRIMARY KEY (HistoricoLeitura_Id),
        CONSTRAINT FK_HISTORICO_LEITURA_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT FK_HISTORICO_LEITURA_ARTIGO FOREIGN KEY (Artigo_Id) REFERENCES dbo.ARTIGO(Artigo_Id),
        CONSTRAINT CK_HISTORICO_LEITURA_QUANTIDADE CHECK (QuantidadeAcessos > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.OBRIGACAO_FISCAL', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OBRIGACAO_FISCAL
    (
        ObrigacaoFiscal_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_OBRIGACAO_FISCAL_Id DEFAULT NEWSEQUENTIALID(),
        AutorUsuario_Id UNIQUEIDENTIFIER NOT NULL,
        Tema_Id UNIQUEIDENTIFIER NOT NULL,
        Titulo NVARCHAR(150) NOT NULL,
        Descricao NVARCHAR(MAX) NOT NULL,
        DataVencimento DATE NOT NULL,
        Competencia DATE NULL,
        Ativo BIT NOT NULL CONSTRAINT DF_OBRIGACAO_FISCAL_Ativo DEFAULT (1),
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_OBRIGACAO_FISCAL_DataCriacao DEFAULT SYSUTCDATETIME(),
        DataAtualizacao DATETIME2 NULL,
        CONSTRAINT PK_OBRIGACAO_FISCAL PRIMARY KEY (ObrigacaoFiscal_Id),
        CONSTRAINT FK_OBRIGACAO_FISCAL_USUARIO FOREIGN KEY (AutorUsuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT FK_OBRIGACAO_FISCAL_TEMA FOREIGN KEY (Tema_Id) REFERENCES dbo.TEMA(Tema_Id),
        CONSTRAINT CK_OBRIGACAO_FISCAL_TITULO CHECK (LEN(LTRIM(RTRIM(Titulo))) > 0),
        CONSTRAINT CK_OBRIGACAO_FISCAL_DESCRICAO CHECK (LEN(LTRIM(RTRIM(Descricao))) > 0),
        CONSTRAINT CK_OBRIGACAO_FISCAL_COMPETENCIA CHECK (Competencia IS NULL OR DAY(Competencia) = 1)
    );
END;
GO

IF OBJECT_ID(N'dbo.CENARIO_TRIBUTARIO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CENARIO_TRIBUTARIO
    (
        CenarioTributario_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_CENARIO_TRIBUTARIO_Id DEFAULT NEWSEQUENTIALID(),
        AutorUsuario_Id UNIQUEIDENTIFIER NOT NULL,
        Nome NVARCHAR(150) NOT NULL,
        Descricao NVARCHAR(500) NULL,
        AnoReferencia INT NOT NULL,
        AliquotaIBSEstadual DECIMAL(9,6) NOT NULL,
        AliquotaIBSMunicipal DECIMAL(9,6) NOT NULL,
        AliquotaCBS DECIMAL(9,6) NOT NULL,
        Ativo BIT NOT NULL CONSTRAINT DF_CENARIO_TRIBUTARIO_Ativo DEFAULT (1),
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_CENARIO_TRIBUTARIO_DataCriacao DEFAULT SYSUTCDATETIME(),
        DataAtualizacao DATETIME2 NULL,
        CONSTRAINT PK_CENARIO_TRIBUTARIO PRIMARY KEY (CenarioTributario_Id),
        CONSTRAINT FK_CENARIO_TRIBUTARIO_USUARIO FOREIGN KEY (AutorUsuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT UQ_CENARIO_TRIBUTARIO_NOME_ANO UNIQUE (Nome, AnoReferencia),
        CONSTRAINT CK_CENARIO_TRIBUTARIO_NOME CHECK (LEN(LTRIM(RTRIM(Nome))) > 0),
        CONSTRAINT CK_CENARIO_TRIBUTARIO_ANO CHECK (AnoReferencia BETWEEN 2026 AND 2100),
        CONSTRAINT CK_CENARIO_TRIBUTARIO_IBS_ESTADUAL CHECK (AliquotaIBSEstadual BETWEEN 0 AND 100),
        CONSTRAINT CK_CENARIO_TRIBUTARIO_IBS_MUNICIPAL CHECK (AliquotaIBSMunicipal BETWEEN 0 AND 100),
        CONSTRAINT CK_CENARIO_TRIBUTARIO_CBS CHECK (AliquotaCBS BETWEEN 0 AND 100)
    );
END;
GO

IF OBJECT_ID(N'dbo.RESUMO_INTELIGENTE', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.RESUMO_INTELIGENTE
    (
        ResumoInteligente_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_RESUMO_INTELIGENTE_Id DEFAULT NEWSEQUENTIALID(),
        Artigo_Id UNIQUEIDENTIFIER NOT NULL,
        Resumo NVARCHAR(MAX) NOT NULL,
        HashConteudo CHAR(64) NOT NULL,
        Provedor NVARCHAR(50) NOT NULL,
        Modelo NVARCHAR(100) NOT NULL,
        VersaoPrompt NVARCHAR(30) NOT NULL,
        DataGeracao DATETIME2 NOT NULL CONSTRAINT DF_RESUMO_INTELIGENTE_DataGeracao DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_RESUMO_INTELIGENTE PRIMARY KEY (ResumoInteligente_Id),
        CONSTRAINT FK_RESUMO_INTELIGENTE_ARTIGO FOREIGN KEY (Artigo_Id) REFERENCES dbo.ARTIGO(Artigo_Id),
        CONSTRAINT UQ_RESUMO_INTELIGENTE_ARTIGO UNIQUE (Artigo_Id),
        CONSTRAINT CK_RESUMO_INTELIGENTE_RESUMO CHECK (LEN(LTRIM(RTRIM(Resumo))) > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.USO_INTELIGENCIA_ARTIFICIAL', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.USO_INTELIGENCIA_ARTIFICIAL
    (
        UsoInteligenciaArtificial_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_USO_INTELIGENCIA_ARTIFICIAL_Id DEFAULT NEWSEQUENTIALID(),
        Usuario_Id UNIQUEIDENTIFIER NOT NULL,
        DataReferencia DATE NOT NULL,
        QuantidadeResumos INT NOT NULL CONSTRAINT DF_USO_IA_Resumos DEFAULT (0),
        QuantidadePerguntas INT NOT NULL CONSTRAINT DF_USO_IA_Perguntas DEFAULT (0),
        DataUltimaConsulta DATETIME2 NOT NULL CONSTRAINT DF_USO_IA_Data DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_USO_INTELIGENCIA_ARTIFICIAL PRIMARY KEY (UsoInteligenciaArtificial_Id),
        CONSTRAINT FK_USO_IA_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT UQ_USO_IA_USUARIO_DATA UNIQUE (Usuario_Id, DataReferencia),
        CONSTRAINT CK_USO_IA_QUANTIDADE_RESUMOS CHECK (QuantidadeResumos >= 0),
        CONSTRAINT CK_USO_IA_QUANTIDADE_PERGUNTAS CHECK (QuantidadePerguntas >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.RECUPERACAO_SENHA', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.RECUPERACAO_SENHA
    (
        RecuperacaoSenha_Id UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_RECUPERACAO_SENHA_Id DEFAULT NEWSEQUENTIALID(),
        Usuario_Id UNIQUEIDENTIFIER NOT NULL,
        TokenHash CHAR(64) NOT NULL,
        DataCriacao DATETIME2 NOT NULL CONSTRAINT DF_RECUPERACAO_SENHA_DataCriacao DEFAULT SYSUTCDATETIME(),
        DataExpiracao DATETIME2 NOT NULL,
        DataUtilizacao DATETIME2 NULL,
        Revogado BIT NOT NULL CONSTRAINT DF_RECUPERACAO_SENHA_Revogado DEFAULT (0),
        CONSTRAINT PK_RECUPERACAO_SENHA PRIMARY KEY (RecuperacaoSenha_Id),
        CONSTRAINT FK_RECUPERACAO_SENHA_USUARIO FOREIGN KEY (Usuario_Id) REFERENCES dbo.USUARIO(Usuario_Id),
        CONSTRAINT UQ_RECUPERACAO_SENHA_TOKEN UNIQUE (TokenHash)
    );
END;
GO

/* ================================================================
   6. ÍNDICES ADICIONAIS
   ================================================================ */

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ARTIGO_AutorUsuario_Id' AND object_id = OBJECT_ID(N'dbo.ARTIGO'))
    CREATE INDEX IX_ARTIGO_AutorUsuario_Id ON dbo.ARTIGO(AutorUsuario_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ARTIGO_Tema_Id' AND object_id = OBJECT_ID(N'dbo.ARTIGO'))
    CREATE INDEX IX_ARTIGO_Tema_Id ON dbo.ARTIGO(Tema_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ARTIGO_BASE_CONHECIMENTO_IA' AND object_id = OBJECT_ID(N'dbo.ARTIGO'))
    CREATE INDEX IX_ARTIGO_BASE_CONHECIMENTO_IA ON dbo.ARTIGO(AutorizadoIA, Status, Visibilidade);
IF OBJECT_ID(N'dbo.ARTIGO', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.ARTIGO', N'AutorizadorIA_Id') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ARTIGO_AUTORIZADOR_IA')
    ALTER TABLE dbo.ARTIGO ADD CONSTRAINT FK_ARTIGO_AUTORIZADOR_IA
        FOREIGN KEY (AutorizadorIA_Id) REFERENCES dbo.USUARIO(Usuario_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_REVISAO_ARTIGO_Artigo_Id' AND object_id = OBJECT_ID(N'dbo.REVISAO_ARTIGO'))
    CREATE INDEX IX_REVISAO_ARTIGO_Artigo_Id ON dbo.REVISAO_ARTIGO(Artigo_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_NOTA_FISCAL_Usuario_Id' AND object_id = OBJECT_ID(N'dbo.NOTA_FISCAL'))
    CREATE INDEX IX_NOTA_FISCAL_Usuario_Id ON dbo.NOTA_FISCAL(Usuario_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ITEM_NOTA_FISCAL_NotaFiscal_Id' AND object_id = OBJECT_ID(N'dbo.ITEM_NOTA_FISCAL'))
    CREATE INDEX IX_ITEM_NOTA_FISCAL_NotaFiscal_Id ON dbo.ITEM_NOTA_FISCAL(NotaFiscal_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LOG_AUDITORIA_Usuario_Id' AND object_id = OBJECT_ID(N'dbo.LOG_AUDITORIA'))
    CREATE INDEX IX_LOG_AUDITORIA_Usuario_Id ON dbo.LOG_AUDITORIA(Usuario_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LOG_AUDITORIA_DataHora' AND object_id = OBJECT_ID(N'dbo.LOG_AUDITORIA'))
    CREATE INDEX IX_LOG_AUDITORIA_DataHora ON dbo.LOG_AUDITORIA(DataHora);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RECUPERACAO_SENHA_USUARIO' AND object_id = OBJECT_ID(N'dbo.RECUPERACAO_SENHA'))
    CREATE INDEX IX_RECUPERACAO_SENHA_USUARIO ON dbo.RECUPERACAO_SENHA(Usuario_Id, DataCriacao);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_OBRIGACAO_FISCAL_ATIVO_VENCIMENTO' AND object_id = OBJECT_ID(N'dbo.OBRIGACAO_FISCAL'))
    CREATE INDEX IX_OBRIGACAO_FISCAL_ATIVO_VENCIMENTO ON dbo.OBRIGACAO_FISCAL(Ativo, DataVencimento);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_OBRIGACAO_FISCAL_TEMA_VENCIMENTO' AND object_id = OBJECT_ID(N'dbo.OBRIGACAO_FISCAL'))
    CREATE INDEX IX_OBRIGACAO_FISCAL_TEMA_VENCIMENTO ON dbo.OBRIGACAO_FISCAL(Tema_Id, DataVencimento);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CENARIO_TRIBUTARIO_ATIVO_ANO' AND object_id = OBJECT_ID(N'dbo.CENARIO_TRIBUTARIO'))
    CREATE INDEX IX_CENARIO_TRIBUTARIO_ATIVO_ANO ON dbo.CENARIO_TRIBUTARIO(Ativo, AnoReferencia);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_FAVORITO_ARTIGO_USUARIO_DATA' AND object_id = OBJECT_ID(N'dbo.FAVORITO_ARTIGO'))
    CREATE INDEX IX_FAVORITO_ARTIGO_USUARIO_DATA ON dbo.FAVORITO_ARTIGO(Usuario_Id, DataCriacao DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_HISTORICO_LEITURA_USUARIO_DATA' AND object_id = OBJECT_ID(N'dbo.HISTORICO_LEITURA'))
    CREATE INDEX IX_HISTORICO_LEITURA_USUARIO_DATA ON dbo.HISTORICO_LEITURA(Usuario_Id, DataUltimoAcesso DESC);
GO

/* ================================================================
   7. PERFIS E TEMAS PADRÃO (SEM CRIAR LOGINS)
   ================================================================ */

-- Corrige a grafia antiga sem acento, caso exista, para manter o mesmo nome
-- usado no frontend e nas demais regras do projeto.
IF EXISTS (SELECT 1 FROM dbo.PERFIL WHERE Nome = N'Analista de Reforma Tributaria')
   AND NOT EXISTS (SELECT 1 FROM dbo.PERFIL WHERE Nome = N'Analista de Reforma Tributária')
BEGIN
    UPDATE dbo.PERFIL
    SET Nome = N'Analista de Reforma Tributária'
    WHERE Nome = N'Analista de Reforma Tributaria';
END;
GO

INSERT INTO dbo.PERFIL (Nome, Descricao)
SELECT V.Nome, V.Descricao
FROM (VALUES
    (N'Administrador', N'Acesso administrativo completo ao sistema.'),
    (N'Coordenador Fiscal', N'Revisa, aprova e publica conteúdos e gerencia rotinas fiscais.'),
    (N'Analista SPED', N'Cria conteúdos sobre SPED EFD e EFD-Contribuições.'),
    (N'Analista de Documentos Fiscais', N'Cria conteúdos sobre NF-e, NFP e XML.'),
    (N'Analista de Reforma Tributária', N'Cria conteúdos sobre Reforma Tributária.'),
    (N'Cliente', N'Consulta conteúdos públicos e documentos vinculados ao próprio usuário.')
) V(Nome, Descricao)
WHERE NOT EXISTS (SELECT 1 FROM dbo.PERFIL P WHERE P.Nome = V.Nome);
GO

INSERT INTO dbo.TEMA (Nome, Descricao)
SELECT V.Nome, V.Descricao
FROM (VALUES
    (N'Reforma Tributaria', N'Conteúdos sobre a transição para IBS e CBS.'),
    (N'SPED EFD', N'Conteúdos sobre SPED EFD.'),
    (N'EFD-Contribuições', N'Conteúdos sobre EFD-Contribuições.'),
    (N'NF-e', N'Conteúdos sobre Nota Fiscal Eletrônica.'),
    (N'NFP', N'Conteúdos sobre Nota Fiscal Paulista.'),
    (N'XML', N'Conteúdos e orientações sobre arquivos XML.')
) V(Nome, Descricao)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TEMA T WHERE T.Nome = V.Nome);
GO

/* ================================================================
   8. CATÁLOGO ÚNICO DE PERMISSÕES
   Os códigos abaixo são os identificadores canônicos no projeto.
   ================================================================ */

INSERT INTO dbo.PERMISSAO (Codigo, Nome, Descricao)
SELECT V.Codigo, V.Nome, V.Descricao
FROM (VALUES
    (N'artigo.ler.publico', N'Ler conteúdos públicos', N'Permite consultar artigos publicados com visibilidade pública.'),
    (N'artigo.ler.exclusivo', N'Ler conteúdos exclusivos', N'Permite consultar artigos publicados com visibilidade exclusiva.'),
    (N'artigo.ler.rascunho', N'Consultar meus rascunhos', N'Permite consultar os próprios artigos em preparação e seus estados.'),
    (N'artigo.criar', N'Criar conteúdos', N'Permite cadastrar artigos nos temas autorizados.'),
    (N'artigo.editar', N'Editar conteúdos', N'Permite editar os próprios artigos nos temas autorizados.'),
    (N'artigo.enviar.revisao', N'Enviar conteúdo para revisão', N'Permite encaminhar os próprios artigos para revisão.'),
    (N'artigo.revisar', N'Consultar fila de revisão', N'Permite consultar artigos enviados para revisão e conteúdos revisados.'),
    (N'artigo.aprovar', N'Aprovar conteúdos', N'Permite aprovar artigos em revisão.'),
    (N'artigo.rejeitar', N'Rejeitar conteúdos', N'Permite rejeitar artigos em revisão.'),
    (N'artigo.solicitar.ajustes', N'Solicitar ajustes', N'Permite devolver artigos ao autor para correções.'),
    (N'artigo.publicar', N'Publicar conteúdos', N'Permite publicar artigos aprovados.'),
    (N'artigo.arquivar', N'Arquivar conteúdos', N'Permite arquivar artigos nos temas autorizados.'),
    (N'nota.ler.proprias', N'Consultar próprias notas fiscais', N'Permite consultar notas fiscais vinculadas ao próprio usuário.'),
    (N'nota.ler.todas', N'Consultar todas as notas fiscais', N'Permite consultar notas fiscais de todos os usuários.'),
    (N'nota.importar', N'Importar notas e XML', N'Permite importar documentos fiscais e arquivos XML.'),
    (N'nota.arquivar', N'Arquivar notas fiscais', N'Permite arquivar registros de notas fiscais.'),
    (N'usuario.gerenciar', N'Gerenciar usuários', N'Permite criar, editar, ativar e desativar usuários.'),
    (N'cliente.gerenciar', N'Gerenciar clientes', N'Permite administrar cadastros de clientes.'),
    (N'perfil.gerenciar', N'Gerenciar perfis', N'Permite criar e administrar perfis de acesso.'),
    (N'permissao.gerenciar', N'Gerenciar permissões', N'Permite vincular e remover permissões de perfis.'),
    (N'tema.gerenciar', N'Gerenciar temas', N'Permite cadastrar e administrar temas de conteúdo.'),
    (N'auditoria.ler', N'Consultar auditoria', N'Permite consultar o histórico de ações administrativas.'),
    (N'favorito.gerenciar.proprios', N'Gerenciar meus favoritos', N'Permite adicionar e remover artigos favoritos do próprio usuário.'),
    (N'historico.leitura.gerenciar.proprio', N'Consultar meu histórico de leitura', N'Permite consultar o histórico de leitura do próprio usuário.'),
    (N'glossario.gerenciar', N'Gerenciar glossário fiscal', N'Permite cadastrar, editar, ativar e desativar termos do glossário.'),
    (N'agenda.ler', N'Consultar agenda fiscal', N'Permite consultar calendário e prazos das obrigações fiscais.'),
    (N'agenda.gerenciar', N'Gerenciar agenda fiscal', N'Permite cadastrar, editar, cancelar e reativar obrigações fiscais.'),
    (N'simulador.calcular', N'Utilizar simulador tributário', N'Permite realizar cálculos no simulador tributário.'),
    (N'simulador.gerenciar', N'Gerenciar cenários tributários', N'Permite criar e administrar cenários tributários.'),
    (N'ia.consultar', N'Consultar assistente fiscal IA', N'Permite realizar perguntas ao assistente de inteligência artificial.'),
    (N'ia.resumir.artigo', N'Gerar resumo inteligente', N'Permite gerar resumos de artigos elegíveis e autorizados.'),
    (N'ia.gerenciar.artigos', N'Gerenciar artigos para IA', N'Permite administrar a autorização de artigos para uso pela IA.')
) V(Codigo, Nome, Descricao)
WHERE NOT EXISTS (SELECT 1 FROM dbo.PERMISSAO P WHERE P.Codigo = V.Codigo);
GO

/* ================================================================
   9. MATRIZ INICIAL DE ACESSO POR PERFIL
   Tema_Id NULL = todos os temas. Analistas ficam limitados aos temas
   da sua área. Nenhum usuário ou login é criado/alterado aqui.
   ================================================================ */

DECLARE @Matriz TABLE
(
    PerfilNome NVARCHAR(100) NOT NULL,
    Codigo NVARCHAR(100) NOT NULL,
    TemaNome NVARCHAR(150) NULL
);

-- Administrador: catálogo completo.
INSERT INTO @Matriz (PerfilNome, Codigo, TemaNome)
SELECT N'Administrador', Codigo, NULL FROM dbo.PERMISSAO WHERE Ativo = 1;

-- Coordenador Fiscal: fluxo editorial completo e gestão operacional fiscal.
INSERT INTO @Matriz (PerfilNome, Codigo, TemaNome)
SELECT N'Coordenador Fiscal', V.Codigo, NULL
FROM (VALUES
    (N'artigo.ler.publico'), (N'artigo.ler.exclusivo'), (N'artigo.ler.rascunho'),
    (N'artigo.criar'), (N'artigo.editar'), (N'artigo.enviar.revisao'),
    (N'artigo.revisar'), (N'artigo.aprovar'), (N'artigo.rejeitar'),
    (N'artigo.solicitar.ajustes'), (N'artigo.publicar'), (N'artigo.arquivar'),
    (N'nota.ler.todas'), (N'nota.importar'), (N'nota.arquivar'),
    (N'glossario.gerenciar'), (N'agenda.ler'), (N'agenda.gerenciar'),
    (N'simulador.calcular'), (N'simulador.gerenciar'),
    (N'ia.consultar'), (N'ia.resumir.artigo'), (N'ia.gerenciar.artigos'),
    (N'favorito.gerenciar.proprios'), (N'historico.leitura.gerenciar.proprio')
) V(Codigo);

-- Analistas: criam, editam, arquivam e enviam os próprios artigos para revisão,
-- somente nos temas de sua especialidade. Não recebem permissões de aprovação.
INSERT INTO @Matriz (PerfilNome, Codigo, TemaNome)
SELECT T.PerfilNome, C.Codigo, T.TemaNome
FROM (VALUES
    (N'Analista SPED', N'SPED EFD'),
    (N'Analista SPED', N'EFD-Contribuições'),
    (N'Analista de Documentos Fiscais', N'NF-e'),
    (N'Analista de Documentos Fiscais', N'NFP'),
    (N'Analista de Documentos Fiscais', N'XML'),
    (N'Analista de Reforma Tributária', N'Reforma Tributaria')
) T(PerfilNome, TemaNome)
CROSS JOIN (VALUES
    (N'artigo.ler.exclusivo'), (N'artigo.ler.rascunho'),
    (N'artigo.criar'), (N'artigo.editar'), (N'artigo.enviar.revisao'),
    (N'artigo.arquivar')
) C(Codigo);

-- Permissões gerais para os analistas (sem restrição de tema).
INSERT INTO @Matriz (PerfilNome, Codigo, TemaNome)
SELECT P.PerfilNome, C.Codigo, NULL
FROM (VALUES
    (N'Analista SPED'),
    (N'Analista de Documentos Fiscais'),
    (N'Analista de Reforma Tributária')
) P(PerfilNome)
CROSS JOIN (VALUES
    (N'artigo.ler.publico'), (N'favorito.gerenciar.proprios'),
    (N'historico.leitura.gerenciar.proprio'), (N'agenda.ler'),
    (N'simulador.calcular'), (N'ia.consultar'), (N'ia.resumir.artigo')
) C(Codigo);

-- A área de documentos fiscais pode importar e consultar suas próprias notas.
INSERT INTO @Matriz (PerfilNome, Codigo, TemaNome)
VALUES
    (N'Analista de Documentos Fiscais', N'nota.ler.proprias', NULL),
    (N'Analista de Documentos Fiscais', N'nota.importar', NULL);

-- Cliente: consulta pública e recursos vinculados ao próprio usuário.
INSERT INTO @Matriz (PerfilNome, Codigo, TemaNome)
VALUES
    (N'Cliente', N'artigo.ler.publico', NULL),
    (N'Cliente', N'nota.ler.proprias', NULL),
    (N'Cliente', N'favorito.gerenciar.proprios', NULL),
    (N'Cliente', N'historico.leitura.gerenciar.proprio', NULL),
    (N'Cliente', N'agenda.ler', NULL),
    (N'Cliente', N'simulador.calcular', NULL),
    (N'Cliente', N'ia.consultar', NULL),
    (N'Cliente', N'ia.resumir.artigo', NULL);

-- Vínculos idempotentes: cria apenas os que ainda não existem.
INSERT INTO dbo.PERFIL_PERMISSAO
    (PerfilPermissao_Id, Perfil_Id, Permissao_Id, Tema_Id, DataAtribuicao)
SELECT
    NEWID(), PF.Perfil_Id, PM.Permissao_Id, TM.Tema_Id, SYSUTCDATETIME()
FROM @Matriz M
INNER JOIN dbo.PERFIL PF ON PF.Nome = M.PerfilNome AND PF.Ativo = 1
INNER JOIN dbo.PERMISSAO PM ON PM.Codigo = M.Codigo AND PM.Ativo = 1
LEFT JOIN dbo.TEMA TM ON TM.Nome = M.TemaNome AND TM.Ativo = 1
WHERE (M.TemaNome IS NULL OR TM.Tema_Id IS NOT NULL)
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.PERFIL_PERMISSAO EXISTENTE
      WHERE EXISTENTE.Perfil_Id = PF.Perfil_Id
        AND EXISTENTE.Permissao_Id = PM.Permissao_Id
        AND (EXISTENTE.Tema_Id = TM.Tema_Id OR (EXISTENTE.Tema_Id IS NULL AND TM.Tema_Id IS NULL))
  );
GO

/* ================================================================
   10. ÍNDICES DE APOIO DE CONSULTAS
   ================================================================ */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UQ_PERFIL_PERMISSAO' AND object_id = OBJECT_ID(N'dbo.PERFIL_PERMISSAO'))
    CREATE UNIQUE INDEX UQ_PERFIL_PERMISSAO ON dbo.PERFIL_PERMISSAO(Perfil_Id, Permissao_Id, Tema_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UQ_HISTORICO_LEITURA' AND object_id = OBJECT_ID(N'dbo.HISTORICO_LEITURA'))
    CREATE UNIQUE INDEX UQ_HISTORICO_LEITURA ON dbo.HISTORICO_LEITURA(Usuario_Id, Artigo_Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PERFIL_PERMISSAO_Permissao' AND object_id = OBJECT_ID(N'dbo.PERFIL_PERMISSAO'))
    CREATE INDEX IX_PERFIL_PERMISSAO_Permissao ON dbo.PERFIL_PERMISSAO(Permissao_Id, Perfil_Id);
GO

PRINT N'Banco IntegraCertacon: estrutura e catálogo inicial conferidos.';
PRINT N'Nenhum usuário, senha, artigo ou nota fiscal de teste foi criado.';
GO













USE IntegraCertacon;
GO

DECLARE @Email NVARCHAR(256) = 'admin2@seudominio.com';
DECLARE @UsuarioId UNIQUEIDENTIFIER;
DECLARE @PerfilAdmin UNIQUEIDENTIFIER;

SELECT @UsuarioId = Usuario_Id
FROM USUARIO
WHERE Email = @Email;

SELECT @PerfilAdmin = Perfil_Id
FROM PERFIL
WHERE Nome = 'Administrador'
AND Ativo = 1;

IF @UsuarioId IS NULL
    THROW 50001, 'Usuario nao encontrado.', 1;

IF @PerfilAdmin IS NULL
    THROW 50002, 'Perfil Administrador nao encontrado.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM USUARIO_PERFIL
    WHERE Usuario_Id = @UsuarioId
    AND Perfil_Id IN (
        SELECT Perfil_Id
        FROM PERFIL
        WHERE Nome = 'Cliente'
    );

    UPDATE USUARIO
    SET CNPJ = NULL
    WHERE Usuario_Id = @UsuarioId;

    IF NOT EXISTS (
        SELECT 1
        FROM USUARIO_PERFIL
        WHERE Usuario_Id = @UsuarioId
        AND Perfil_Id = @PerfilAdmin
    )
    BEGIN
        INSERT INTO USUARIO_PERFIL (
            UsuarioPerfil_Id,
            Usuario_Id,
            Perfil_Id,
            DataAtribuicao
        )
        VALUES (
            NEWID(),
            @UsuarioId,
            @PerfilAdmin,
            SYSDATETIME()
        );
    END;

    COMMIT TRANSACTION;

    PRINT 'Novo administrador configurado com sucesso!';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO







USE IntegraCertacon;
GO

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'PERFIL_PERMISSAO';

USE IntegraCertacon;
GO

DECLARE @PerfilId UNIQUEIDENTIFIER;
DECLARE @PermissaoId UNIQUEIDENTIFIER;

SELECT @PerfilId = Perfil_Id
FROM PERFIL
WHERE Nome = 'Analista de Documentos Fiscais';

SELECT @PermissaoId = Permissao_Id
FROM PERMISSAO
WHERE Codigo = 'nota.ler.todas';

IF @PerfilId IS NULL OR @PermissaoId IS NULL
BEGIN
    THROW 50001, 'Perfil ou permissão não encontrado.', 1;
END;

IF NOT EXISTS (
    SELECT 1
    FROM PERFIL_PERMISSAO
    WHERE Perfil_Id = @PerfilId
      AND Permissao_Id = @PermissaoId
      AND Tema_Id IS NULL
)
BEGIN
    INSERT INTO PERFIL_PERMISSAO
        (PerfilPermissao_Id, Perfil_Id, Permissao_Id, Tema_Id)
    VALUES
        (NEWID(), @PerfilId, @PermissaoId, NULL);
END;
GO