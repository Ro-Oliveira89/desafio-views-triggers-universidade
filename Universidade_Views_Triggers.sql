/*
====================================================
PROJETO - VIEWS E TRIGGERS
BANCO DE DADOS UNIVERSIDADE
Autor: Rodrigo Oliveira
====================================================
*/

/*
====================================================
1. SELEÇÃO DO BANCO
====================================================
*/

USE universidade;

/*
====================================================
2. VIEWS
====================================================
*/

/*
VIEW 1

Número de pessoas por departamento e localidade
*/

DROP VIEW IF EXISTS vw_departamento_localidade;

CREATE VIEW vw_departamento_localidade AS
SELECT
    d.Nome AS Departamento,
    d.Campus AS Localidade,
    (
        COUNT(DISTINCT p.idProfessor) +
        COUNT(DISTINCT a.idAluno)
    ) AS TotalPessoas
FROM Departamento d
LEFT JOIN Professor p
    ON d.idDepartamento = p.Departamento_idDepartamento
LEFT JOIN Curso c
    ON d.idDepartamento = c.Departamento_idDepartamento
LEFT JOIN Aluno_matriculado_Curso amc
    ON c.idCurso = amc.Curso_idCurso
LEFT JOIN Aluno a
    ON amc.Aluno_idAluno = a.idAluno
GROUP BY
    d.idDepartamento,
    d.Nome,
    d.Campus;

/*
VIEW 2

Lista de departamentos e coordenadores
*/

DROP VIEW IF EXISTS vw_departamentos_coordenadores;

CREATE VIEW vw_departamentos_coordenadores AS
SELECT
    d.Nome AS Departamento,
    pe.Nome AS Coordenador
FROM Departamento d
INNER JOIN Professor p
    ON d.idProfessor_coordenador = p.idProfessor
INNER JOIN Pessoa pe
    ON p.Pessoa_idPessoa = pe.idPessoa;

/*
VIEW 3

Cursos com maior número de alunos
*/

DROP VIEW IF EXISTS vw_cursos_maior_numero_alunos;

CREATE VIEW vw_cursos_maior_numero_alunos AS
SELECT
    c.Nome AS Curso,
    COUNT(amc.Aluno_idAluno) AS TotalAlunos
FROM Curso c
INNER JOIN Aluno_matriculado_Curso amc
    ON c.idCurso = amc.Curso_idCurso
GROUP BY
    c.idCurso,
    c.Nome;

/*
VIEW 4

Cursos, departamentos e coordenadores
*/

DROP VIEW IF EXISTS vw_cursos_departamentos_coordenadores;

CREATE VIEW vw_cursos_departamentos_coordenadores AS
SELECT
    c.Nome AS Curso,
    d.Nome AS Departamento,
    pe.Nome AS Coordenador
FROM Curso c
INNER JOIN Departamento d
    ON c.Departamento_idDepartamento = d.idDepartamento
INNER JOIN Professor p
    ON d.idProfessor_coordenador = p.idProfessor
INNER JOIN Pessoa pe
    ON p.Pessoa_idPessoa = pe.idPessoa;

/*
VIEW 5

Professores coordenadores
*/

DROP VIEW IF EXISTS vw_professores_coordenadores;

CREATE VIEW vw_professores_coordenadores AS
SELECT
    pe.Nome AS Professor,
    d.Nome AS Departamento
FROM Professor p
INNER JOIN Pessoa pe
    ON p.Pessoa_idPessoa = pe.idPessoa
INNER JOIN Departamento d
    ON p.idProfessor = d.idProfessor_coordenador;
    
/*
====================================================
3. USUÁRIOS E PERMISSÕES
====================================================
*/

/*
USUÁRIO COORDENADOR
*/

CREATE USER IF NOT EXISTS
'coordenador'@'localhost'
IDENTIFIED BY 'Coord123';

/*
USUÁRIO ALUNO
*/

CREATE USER IF NOT EXISTS
'aluno'@'localhost'
IDENTIFIED BY 'Aluno123';

/*
PERMISSÕES DO COORDENADOR

Pode consultar informações de professores,
departamentos e views gerenciais.
*/

GRANT SELECT
ON universidade.Professor
TO 'coordenador'@'localhost';

GRANT SELECT
ON universidade.Departamento
TO 'coordenador'@'localhost';

GRANT SELECT
ON universidade.vw_departamentos_coordenadores
TO 'coordenador'@'localhost';

GRANT SELECT
ON universidade.vw_professores_coordenadores
TO 'coordenador'@'localhost';

GRANT SELECT
ON universidade.vw_departamento_localidade
TO 'coordenador'@'localhost';

/*
PERMISSÕES DO ALUNO

Possui acesso apenas à tabela Aluno.
*/

GRANT SELECT
ON universidade.Aluno
TO 'aluno'@'localhost';

FLUSH PRIVILEGES;

/*
====================================================
4. TABELAS DE AUDITORIA
====================================================
*/

/*
Tabela para armazenar alunos excluídos
*/

DROP TABLE IF EXISTS Aluno_Excluido;

CREATE TABLE Aluno_Excluido(
    idAluno INT,
    Matricula VARCHAR(50),
    DataExclusao DATETIME
);

/*
Tabela para armazenar histórico
de alteração de matrícula
*/

DROP TABLE IF EXISTS Log_Matricula;

CREATE TABLE Log_Matricula(
    idLog INT AUTO_INCREMENT PRIMARY KEY,
    idAluno INT,
    MatriculaAntiga VARCHAR(50),
    MatriculaNova VARCHAR(50),
    DataAlteracao DATETIME
);

/*
====================================================
5. TRIGGERS
====================================================
*/

/*
TRIGGER BEFORE DELETE

Armazena informações do aluno antes
da exclusão.
*/

DROP TRIGGER IF EXISTS trg_before_delete_aluno;

DELIMITER $$

CREATE TRIGGER trg_before_delete_aluno
BEFORE DELETE
ON Aluno
FOR EACH ROW
BEGIN

    INSERT INTO Aluno_Excluido
    (
        idAluno,
        Matricula,
        DataExclusao
    )
    VALUES
    (
        OLD.idAluno,
        OLD.Matricula,
        NOW()
    );

END $$

DELIMITER ;

/*
TRIGGER BEFORE UPDATE

Armazena histórico de alteração
de matrícula.
*/

DROP TRIGGER IF EXISTS trg_before_update_aluno;

DELIMITER $$

CREATE TRIGGER trg_before_update_aluno
BEFORE UPDATE
ON Aluno
FOR EACH ROW
BEGIN

    INSERT INTO Log_Matricula
    (
        idAluno,
        MatriculaAntiga,
        MatriculaNova,
        DataAlteracao
    )
    VALUES
    (
        OLD.idAluno,
        OLD.Matricula,
        NEW.Matricula,
        NOW()
    );

END $$

DELIMITER ;

/*
====================================================
6. TESTES DAS TRIGGERS
====================================================

TESTE UPDATE

UPDATE Aluno
SET Matricula = 'ADS2029999'
WHERE idAluno = 2;

SELECT * FROM Log_Matricula;


TESTE DELETE

DELETE FROM Aluno
WHERE idAluno = 6;

SELECT * FROM Aluno_Excluido;

====================================================
FIM DO PROJETO
====================================================
*/