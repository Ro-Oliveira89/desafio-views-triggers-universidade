# Views e Triggers - Universidade

## Descrição do Projeto

Projeto desenvolvido em MySQL com o objetivo de aplicar conceitos de:

- Views
- Controle de acesso com usuários e permissões
- Triggers
- Auditoria de dados

O projeto utiliza o banco de dados Universidade, criado a partir de um modelo relacional acadêmico, permitindo consultas gerenciais através de views e rastreamento de alterações por meio de triggers.

---

## Estrutura do Projeto

Arquivos disponíveis no repositório:

- Universidade_Views_Triggers.sql
- Modelo_Relacional_Universidade.mwb

---

## Parte 1 - Personalizando acessos com Views

Foram criadas as seguintes views:

### 1. Número de pessoas por departamento e localidade

View responsável por apresentar a quantidade de professores e alunos vinculados a cada departamento e campus.

### 2. Lista de departamentos e coordenadores

Exibe os departamentos juntamente com seus respectivos coordenadores.

### 3. Cursos com maior número de alunos

Apresenta os cursos ordenados pela quantidade de alunos matriculados.

### 4. Cursos, departamentos e coordenadores

Relaciona cursos, departamentos e seus coordenadores.

### 5. Professores coordenadores

Exibe os professores responsáveis pela coordenação dos departamentos.

---

## Controle de Acesso

Foram criados dois perfis de usuário:

### Coordenador

Possui acesso a:

- Professores
- Departamentos
- Views gerenciais

### Aluno

Possui acesso apenas às informações da tabela de alunos.

---

## Parte 2 - Criação de Triggers

### Trigger BEFORE DELETE

Trigger responsável por registrar informações de alunos antes da exclusão.

Tabela utilizada para auditoria:

```sql
Aluno_Excluido
```

Informações armazenadas:

- Identificação do aluno
- Matrícula
- Data da exclusão

### Trigger BEFORE UPDATE

Trigger responsável por registrar alterações realizadas na matrícula dos alunos.

Tabela utilizada para auditoria:

```sql
Log_Matricula
```

Informações armazenadas:

- Identificação do aluno
- Matrícula anterior
- Nova matrícula
- Data da alteração

---

## Tecnologias Utilizadas

- MySQL
- SQL
- MySQL Workbench

---

## Autor

Rodrigo Oliveira

Projeto desenvolvido para fins acadêmicos como parte dos desafios de Banco de Dados.
