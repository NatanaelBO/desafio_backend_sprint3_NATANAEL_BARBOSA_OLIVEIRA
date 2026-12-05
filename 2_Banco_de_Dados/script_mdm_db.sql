-- =====================================================================
-- MDM - Meu Depósito Móvel | Script do banco de dados (MySQL 8)
-- Equivalente ao que o Entity Framework Core gera nas migrations.
-- Uso alternativo: se preferir criar o banco na mão em vez de rodar
-- `dotnet ef database update`, execute este arquivo no MySQL Workbench.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS mdm_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

USE mdm_db;

-- ---------------------------------------------------------------------
-- Usuarios (login JWT, perfis Admin / Cliente, consentimento LGPD)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Usuarios (
  Id             INT            NOT NULL AUTO_INCREMENT,
  Email          VARCHAR(150)   NOT NULL,
  SenhaHash      VARCHAR(300)   NOT NULL,
  Perfil         VARCHAR(20)    NOT NULL,
  AceitouLgpdEm  DATETIME(6)    NOT NULL,
  DataCadastro   DATETIME(6)    NOT NULL,
  PRIMARY KEY (Id),
  UNIQUE KEY IX_Usuarios_Email (Email)
);

-- ---------------------------------------------------------------------
-- Categorias (slug como chave: alvenaria, ceramica, pintura, ferramentas)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Categorias (
  Id     VARCHAR(50)  NOT NULL,
  Nome   VARCHAR(60)  NOT NULL,
  Icone  VARCHAR(60)  NOT NULL,
  PRIMARY KEY (Id)
);

-- ---------------------------------------------------------------------
-- Lojas (slug como chave: ferreira-costa, fazendao)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Lojas (
  Id         VARCHAR(50)    NOT NULL,
  Nome       VARCHAR(100)   NOT NULL,
  Iniciais   VARCHAR(5)     NOT NULL,
  LogoUrl    VARCHAR(300)   NULL,
  CapaUrl    VARCHAR(300)   NULL,
  Avaliacao  DECIMAL(2,1)   NOT NULL,
  PRIMARY KEY (Id)
);

-- ---------------------------------------------------------------------
-- LojaCategorias: relacionamento N:N (categorias que cada loja atende)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS LojaCategorias (
  LojaId       VARCHAR(50) NOT NULL,
  CategoriaId  VARCHAR(50) NOT NULL,
  PRIMARY KEY (LojaId, CategoriaId),
  CONSTRAINT FK_LojaCategorias_Lojas      FOREIGN KEY (LojaId)      REFERENCES Lojas (Id)      ON DELETE CASCADE,
  CONSTRAINT FK_LojaCategorias_Categorias FOREIGN KEY (CategoriaId) REFERENCES Categorias (Id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- Produtos (CRUD principal da API) — 1:N com Categorias e com Lojas
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Produtos (
  Id                INT            NOT NULL AUTO_INCREMENT,
  Nome              VARCHAR(120)   NOT NULL,
  Descricao         VARCHAR(500)   NULL,
  Preco             DECIMAL(10,2)  NOT NULL,
  PrecoPromocional  DECIMAL(10,2)  NULL,
  ImagemUrl         VARCHAR(300)   NULL,
  Estoque           INT            NOT NULL,
  DataCadastro      DATETIME(6)    NOT NULL,
  CategoriaId       VARCHAR(50)    NOT NULL,
  LojaId            VARCHAR(50)    NOT NULL,
  PRIMARY KEY (Id),
  CONSTRAINT FK_Produtos_Categorias FOREIGN KEY (CategoriaId) REFERENCES Categorias (Id) ON DELETE RESTRICT,
  CONSTRAINT FK_Produtos_Lojas      FOREIGN KEY (LojaId)      REFERENCES Lojas (Id)      ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- Dados iniciais (a API também cria esses dados ao subir pela 1ª vez)
-- ATENÇÃO: o usuário Admin NÃO é criado aqui, porque a senha precisa de
-- hash do ASP.NET Identity. Ele é criado automaticamente pela API
-- na primeira execução (admin@mdm.com / Admin@123).
-- ---------------------------------------------------------------------
INSERT INTO Categorias (Id, Nome, Icone) VALUES
('alvenaria',   'Alvenaria',   'bi-bricks'),
('ceramica',    'Cerâmica',    'bi-grid-3x3-gap-fill'),
('pintura',     'Pintura',     'bi-paint-bucket'),
('ferramentas', 'Ferramentas', 'bi-tools');

INSERT INTO Lojas (Id, Nome, Iniciais, LogoUrl, CapaUrl, Avaliacao) VALUES
('ferreira-costa', 'Ferreira Costa', 'FC', 'stores/ferreira-costa.svg', NULL, 4.5),
('fazendao',       'Fazendão',       'FZ', 'stores/fazendao.png',       NULL, 4.0);

INSERT INTO LojaCategorias (LojaId, CategoriaId)
SELECT l.Id, c.Id FROM Lojas l CROSS JOIN Categorias c;

INSERT INTO Produtos (Nome, Preco, PrecoPromocional, ImagemUrl, Estoque, DataCadastro, CategoriaId, LojaId) VALUES
('Cimento CP-II 50kg',                 32.90, NULL,  'products/fc-cimento-cp2.png',        120,  UTC_TIMESTAMP(6), 'alvenaria',   'ferreira-costa'),
('Tijolo 6 Furos (milheiro)',         890.00, NULL,  'products/fc-tijolo-6furos.png',       40,  UTC_TIMESTAMP(6), 'alvenaria',   'ferreira-costa'),
('Porcelanato 60x60 Acetinado (m²)',   54.90, 44.90, 'products/fc-porcelanato-60x60.png',  300,  UTC_TIMESTAMP(6), 'ceramica',    'ferreira-costa'),
('Pastilha de Vidro Azul (placa)',     18.50, NULL,  'products/fc-pastilha-vidro.png',     150,  UTC_TIMESTAMP(6), 'ceramica',    'ferreira-costa'),
('Tinta Acrílica Premium 18L Branco', 249.90, NULL,  'products/fc-tinta-acrilica.png',      25,  UTC_TIMESTAMP(6), 'pintura',     'ferreira-costa'),
('Rolo de Pintura Antigotas 23cm',     24.90, NULL,  'products/fc-rolo-pintura.png',        90,  UTC_TIMESTAMP(6), 'pintura',     'ferreira-costa'),
('Furadeira de Impacto 750W',         189.90, NULL,  'products/fc-furadeira.png',           15,  UTC_TIMESTAMP(6), 'ferramentas', 'ferreira-costa'),
('Jogo de Chaves Combinadas 12 Peças', 89.90, NULL,  'products/fc-jogo-chaves.png',          0,  UTC_TIMESTAMP(6), 'ferramentas', 'ferreira-costa'),
('Cimento CP-II 50kg',                 31.50, NULL,  'products/fz-cimento-cp2.png',        200,  UTC_TIMESTAMP(6), 'alvenaria',   'fazendao'),
('Bloco de Concreto 14x19x39',          4.20, NULL,  'products/fz-bloco-concreto.png',    2000,  UTC_TIMESTAMP(6), 'alvenaria',   'fazendao'),
('Piso Cerâmico 45x45 (m²)',           29.90, NULL,  'products/fz-piso-ceramico.png',      500,  UTC_TIMESTAMP(6), 'ceramica',    'fazendao'),
('Rejunte Flexível 1kg Cinza',         14.90, 11.90, 'products/fz-rejunte.png',             80,  UTC_TIMESTAMP(6), 'ceramica',    'fazendao'),
('Tinta Látex PVA 18L Branco',        179.90, NULL,  'products/fz-tinta-latex.png',         35,  UTC_TIMESTAMP(6), 'pintura',     'fazendao'),
('Kit 3 Pincéis Profissionais',        32.90, NULL,  'products/fz-pincel-set.png',          70,  UTC_TIMESTAMP(6), 'pintura',     'fazendao'),
('Marreta 2kg Cabo Fibra',             69.90, NULL,  'products/fz-marreta.png',             20,  UTC_TIMESTAMP(6), 'ferramentas', 'fazendao'),
('Trena 5m Profissional',              29.90, NULL,  'products/fz-trena.png',               60,  UTC_TIMESTAMP(6), 'ferramentas', 'fazendao');

-- Conferência
SELECT (SELECT COUNT(*) FROM Categorias) AS categorias,
       (SELECT COUNT(*) FROM Lojas)      AS lojas,
       (SELECT COUNT(*) FROM Produtos)   AS produtos;
