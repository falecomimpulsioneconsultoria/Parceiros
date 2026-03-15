# Sistema de Gestão de Parceiros & Clientes

Este é um sistema completo de Gestão de Parceiros de Negócio, construído com React, TypeScript, Tailwind CSS e preparado para integração com Supabase.

## Como configurar o Backend (Supabase)

1. Crie um projeto no [Supabase](https://supabase.com/).
2. Vá até o **SQL Editor** no painel do Supabase.
3. Copie o conteúdo do arquivo `database.sql` (encontrado na raiz deste projeto) e execute-o. Isso criará todas as tabelas, enums, RLS policies, triggers e views necessárias.
4. Vá até as configurações do seu projeto no Supabase (Settings > API) e copie a **URL** e a **anon key**.
5. No painel do AI Studio, abra o menu de configurações (ícone de engrenagem) e adicione as seguintes variáveis no painel de **Secrets**:
   - `VITE_SUPABASE_URL`: Sua URL do Supabase
   - `VITE_SUPABASE_ANON_KEY`: Sua anon key do Supabase

## Funcionalidades Implementadas

- **Autenticação**: Login e Cadastro integrados com Supabase Auth.
- **Dashboard**: Visão geral de clientes, negócios, receita e comissões.
- **Clientes**: Listagem e gestão de clientes.
- **Negócios**: Listagem de negócios/oportunidades.
- **Kanban**: Visualização de negócios em formato Kanban com Drag & Drop (usando `@dnd-kit`).
- **Comissões**: Acompanhamento de comissões pendentes, liberadas e pagas.
- **QR Codes**: Geração de QR Codes e links de indicação para captação de clientes e novos parceiros.

## Estrutura do Projeto

O projeto segue uma arquitetura modular:
- `src/components`: Componentes reutilizáveis (Layout, Kanban, Auth).
- `src/pages`: Páginas da aplicação.
- `src/store`: Gerenciamento de estado global (Zustand).
- `src/lib`: Configurações e utilitários (Supabase client).
