CREATE DATABASE zakfit;
USE zakfit;

CREATE TABLE utilisateur (
  id CHAR(36) NOT NULL,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL,
  mot_de_passe_hash VARCHAR(255) NOT NULL,
  taille_cm DECIMAL(5,2) NULL,
  poids_kg DECIMAL(5,2) NULL,

  CONSTRAINT pk_utilisateur PRIMARY KEY (id),
  CONSTRAINT uq_utilisateur_email UNIQUE (email),
  CONSTRAINT chk_utilisateur_taille CHECK (taille_cm IS NULL OR taille_cm > 0),
  CONSTRAINT chk_utilisateur_poids CHECK (poids_kg IS NULL OR poids_kg > 0)
);

CREATE TABLE repas (
  id CHAR(36) NOT NULL,
  utilisateur_id CHAR(36) NOT NULL,
  date_heure DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  type ENUM('petit_dejeuner', 'dejeuner', 'diner', 'collation') NOT NULL,

  CONSTRAINT pk_repas PRIMARY KEY (id),
  CONSTRAINT fk_repas_utilisateur
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateur(id)
    ON DELETE CASCADE
);

CREATE TABLE aliment (
  id CHAR(36) NOT NULL,
  nom VARCHAR(150) NOT NULL,
  calories_pour_100g DECIMAL(8,2) NOT NULL,
  proteines_pour_100g DECIMAL(7,2) NOT NULL,
  glucides_pour_100g DECIMAL(7,2) NOT NULL,
  lipides_pour_100g DECIMAL(7,2) NOT NULL,

  CONSTRAINT pk_aliment PRIMARY KEY (id),
  CONSTRAINT chk_aliment_calories CHECK (calories_pour_100g >= 0),
  CONSTRAINT chk_aliment_proteines CHECK (proteines_pour_100g >= 0),
  CONSTRAINT chk_aliment_glucides CHECK (glucides_pour_100g >= 0),
  CONSTRAINT chk_aliment_lipides CHECK (lipides_pour_100g >= 0)
);

CREATE TABLE ligne_repas (
  id CHAR(36) NOT NULL,
  repas_id CHAR(36) NOT NULL,
  aliment_id CHAR(36) NOT NULL,
  quantite_grammes DECIMAL(8,2) NOT NULL,

  CONSTRAINT pk_ligne_repas PRIMARY KEY (id),
  CONSTRAINT chk_ligne_repas_quantite CHECK (quantite_grammes > 0),
  CONSTRAINT fk_ligne_repas_repas
    FOREIGN KEY (repas_id) REFERENCES repas(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_ligne_repas_aliment
    FOREIGN KEY (aliment_id) REFERENCES aliment(id)
    ON DELETE RESTRICT
);

CREATE TABLE activite (
  id CHAR(36) NOT NULL,
  utilisateur_id CHAR(36) NOT NULL,
  type ENUM('cardio', 'musculation', 'yoga', 'marche') NOT NULL,
  date_heure DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  duree_minutes INT UNSIGNED NOT NULL,
  calories_brulees DECIMAL(8,2) NULL,

  CONSTRAINT pk_activite PRIMARY KEY (id),
  CONSTRAINT chk_activite_duree CHECK (duree_minutes > 0),
  CONSTRAINT chk_activite_calories
    CHECK (calories_brulees IS NULL OR calories_brulees >= 0),
  CONSTRAINT fk_activite_utilisateur
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateur(id)
    ON DELETE CASCADE
);

CREATE TABLE objectif (
  id CHAR(36) NOT NULL,
  utilisateur_id CHAR(36) NOT NULL,
  type ENUM('calories_quotidiennes', 'activite_physique') NOT NULL,
  valeur_cible DECIMAL(10,2) NOT NULL,
  unite ENUM('kcal_jour', 'minutes_semaine', 'seances_semaine', 'kcal_semaine') NOT NULL,

  CONSTRAINT pk_objectif PRIMARY KEY (id),
  CONSTRAINT chk_objectif_valeur CHECK (valeur_cible > 0),
  CONSTRAINT fk_objectif_utilisateur
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateur(id)
    ON DELETE CASCADE
);