# Integra Certacon — pacote completo organizado

## Estrutura preservada
- `Front-and/Integra_Certacon`: frontend React/Vite completo.
- `Back-and/ProjetoCertacon`: API ASP.NET Core completa, incluindo Controllers, Models, Services, Data, configurações e arquivos de conteúdo.
- `Banco de dados/IntegraCertacon_Unificado.sql`: consolidação dos quatro scripts SQL da pasta original.
- Demais materiais originais (apresentação, protótipo, Draw.io e documentação) foram preservados.

## O que foi ajustado nesta revisão
- Área de upload de XML com layout em grid para impedir que o texto fique espremido verticalmente; em telas estreitas o botão passa para uma linha própria.
- Mensagens de erro da importação passam a incluir os detalhes retornados pelo backend, quando disponíveis.
- Caminho de armazenamento XML relativo resolvido a partir da raiz da API.
- URL da API no frontend aceita `VITE_API_URL` e remove corretamente uma barra final.
- Serviço de e-mail com nome de arquivo C# corrigido para `EmailService.cs`.
- Scripts SQL originais consolidados em um único arquivo na pasta principal de banco.

## Executar frontend
1. Abra um terminal em `Front-and/Integra_Certacon`.
2. Execute `npm ci`.
3. Crie/ajuste `.env` com `VITE_API_URL=https://localhost:7249` se a API usar essa URL.
4. Execute `npm run dev`.

## Executar API
1. Abra `Back-and/ProjetoCertacon/ProjetoCertacon.csproj` no Visual Studio ou use `dotnet run` na pasta do projeto.
2. Confira `appsettings.json` e `appsettings.Development.json`: connection string, JWT, e-mail, IA e `PastaXml` precisam corresponder ao ambiente local.
3. Não compartilhe chaves, senhas ou tokens reais.

## Banco de dados
- Abra `Banco de dados/IntegraCertacon_Unificado.sql` no SSMS.
- O arquivo contém os quatro scripts originais em sequência. Alguns trechos são scripts de consulta ou dados auxiliares que pressupõem que o banco e registros anteriores já existam. Leia e execute por blocos quando necessário.
- Faça backup antes de executar em um banco que já contenha dados.
- Há também uma cópia/versão de banco no diretório legado `IntegraCertacon/Banco de dados`, preservada porque fazia parte do ZIP original.

## Limites da validação
O pacote foi reorganizado e os arquivos-fonte foram revisados, mas não foi possível executar build completo do .NET/SQL Server neste ambiente. Portanto, não é correto afirmar que todos os fluxos foram testados em runtime. Após abrir localmente, valide build, login, permissões, IA, recuperação de senha e importação de XML.
