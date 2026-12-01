# Integra Certacon — banco unificado e permissões

Esta versão parte do arquivo `Certacon-integra(1).zip` enviado nesta conversa.

## O que foi organizado

- Os quatro arquivos SQL encontrados no pacote (`IntegraCertacon.sql`, `SQLQuery1.sql`, `SQLQuery2.sql` e `SQLQuery3.sql`) foram substituídos por um único script: `Banco de dados/IntegraCertacon_Completo.sql`.
- O script reúne as tabelas usadas pelos `DbSet`/modelos EF Core, incluindo `PERMISSAO` e `PERFIL_PERMISSAO`, que eram referenciadas pelo código mas não eram criadas pelo script inicial.
- Os códigos de permissão foram padronizados para os identificadores usados no backend e no frontend. Exemplo: `artigo.enviar.revisao`.
- Os perfis e temas padrão são inseridos somente quando ainda não existem.
- A grafia de `Analista de Reforma Tributária` fica igual à constante usada no frontend. Se encontrar a antiga grafia sem acento, o script a corrige.
- A navegação lateral e a rota `/conteudos` agora verificam as permissões recebidas da API. Os links de revisão e auditoria aparecem somente para perfis que possuem as permissões correspondentes.

## Perfis iniciais

| Perfil | Acesso principal |
|---|---|
| Administrador | Todas as permissões do sistema |
| Coordenador Fiscal | Revisar, aprovar, rejeitar, solicitar ajustes e publicar conteúdos; ferramentas fiscais de coordenação |
| Analista SPED | Criar e acompanhar os próprios conteúdos nos temas SPED EFD e EFD-Contribuições |
| Analista de Documentos Fiscais | Criar e acompanhar conteúdos de NF-e, NFP e XML; importar e consultar as próprias notas |
| Analista de Reforma Tributária | Criar e acompanhar conteúdos do tema Reforma Tributária |
| Cliente | Consultar conteúdos públicos, próprias notas e recursos pessoais |

As permissões de artigos dos analistas são limitadas por `Tema_Id`. A permissão global usa `Tema_Id = NULL`.

## Como executar o SQL

1. Faça backup do banco atual antes de executar qualquer script.
2. Abra o SQL Server Management Studio e conecte-se à instância correta.
3. Abra `Banco de dados/IntegraCertacon_Completo.sql` e execute.
4. O script cria objetos ausentes e dados de catálogo/perfis/temas. Não contém `DROP TABLE`, não apaga registros e não cria usuários, senhas, artigos ou notas fiscais de teste.
5. Se os logins já existem, eles permanecem no banco. O script não altera `USUARIO` nem atribui automaticamente um perfil a cada login. Confira os vínculos em `USUARIO_PERFIL` e atribua o perfil correto pela tela de gerenciamento de perfis.

O script é apropriado para criação inicial e para acrescentar objetos ausentes. Ele não é uma ferramenta genérica de conversão de qualquer esquema legado: se uma tabela existente tiver colunas com tipos ou nomes diferentes, faça backup e compare o modelo antes de executar alterações manuais.

## Como executar o projeto

### Backend

Abra `ProjetoCertacon/ProjetoCertacon.slnx` no Visual Studio com o SDK .NET exigido pelo `.csproj`. Confira a connection string em `appsettings.json` para apontar para a instância SQL Server correta e execute a API.

### Frontend

Abra `Integra-Front/Integra_Certacon` em um terminal e execute:

```bash
npm install
npm run dev
```

Para gerar a versão de produção:

```bash
npm run build
```

`node_modules`, `bin`, `obj`, `.git` e arquivos de build foram excluídos do pacote para reduzir o tamanho; as dependências são restauradas pelos comandos acima.

## Validação realizada nesta preparação

- Comparação dos códigos de permissão encontrados nos arquivos C# e JSX com o catálogo do SQL unificado: todos os códigos referenciados estão no catálogo.
- Conferência de que os `DbSet` do contexto têm suas tabelas representadas no script unificado.
- Conferência estática dos caminhos e das verificações de permissão no menu e nas rotas.

A compilação integrada do backend não foi executada neste ambiente porque o SDK .NET não está instalado. Faça a compilação no Visual Studio após substituir/abrir o pacote.
