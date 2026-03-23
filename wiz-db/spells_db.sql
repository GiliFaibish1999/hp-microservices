

-- =========================
-- Drop & Create Database
-- =========================
DROP DATABASE IF EXISTS spells_db;
CREATE DATABASE spells_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE spells_db;

-- =========================
-- Create spells table
-- =========================
CREATE TABLE spells (
    spell_id INT(11) NOT NULL AUTO_INCREMENT,
    spell VARCHAR(40) NOT NULL,
    spell_usage VARCHAR(100),
    color ENUM('Blue', 'Red', 'Green', 'Yellow') NOT NULL,
    is_evil BOOLEAN NOT NULL DEFAULT FALSE,
    difficulty INT NOT NULL,
    PRIMARY KEY (spell_id),
    CHECK (difficulty BETWEEN 1 AND 5)
);

-- =========================
-- Insert spell data
-- =========================
INSERT INTO spells (spell, spell_usage, color, is_evil, difficulty) VALUES
('Accio', 'Summoning charm', 'Blue', FALSE, 4),
('Glisseo', 'Turns a staircase into a slide', 'Green', FALSE, 1),
('Impervius', 'Protects caster from a variety of substances, including water and fire', 'Blue', FALSE, 4),
('Wingardium Leviosa/Locomotor', 'Levitates objects', 'Red', FALSE, 2),
('Scourgify', 'Cleans things', 'Yellow', FALSE, 1),
('Portus', 'Creates a portkey', 'Red', FALSE, 1),
('Orchideous', 'Grows flowers from end of wand', 'Red', FALSE, 1),
('Lumos', 'Makes wand emit light', 'Yellow', FALSE, 1),
('Reparo', 'Repairs broken objects', 'Red', FALSE, 2),
('Reducio', 'Shrinks objects', 'Green', TRUE, 4),
('Pack', 'Packs trunks and luggage', 'Yellow', FALSE, 1),
('Riddikulus', 'Transforms Boggarts into a humorous shape', 'Yellow', FALSE, 2),
('Protego', 'Shields caster from curses', 'Red', FALSE, 5),
('Muffliato', 'Keeps others nearby from overhearing conversations', 'Red', FALSE, 3),
('Silencio/Langlock', 'Stops someone from talking', 'Green', TRUE, 3),
('Expelliarmus', 'Disarming Charm', 'Red', FALSE, 5),
('Oblivate', 'Erases memories', 'Blue', TRUE, 4),
('Episkey', 'Heals minor injuries', 'Blue', FALSE, 2),
('Tergeo', 'Cleans off surfaces', 'Yellow', FALSE, 1),
('Relashio', 'Forces target to let go of whatever they''re holding', 'Red', FALSE, 3),
('Confundo', 'Causes confusions and makes others easily susceptible to influence', 'Green', TRUE, 5),
('Expecto Patronum', 'Patronus Charm', 'Blue', FALSE, 3),
('Ferula', 'Conjures bandages', 'Blue', FALSE, 3),
('Evanesco', 'Vanishing spell', 'Red', FALSE, 5),
('Alohomora', 'Opens locks', 'Red', FALSE, 3),
('Nox', 'Turns off lumos', 'Blue', FALSE, 1),
('Quietus', 'Quiets magically amplified voice', 'Green', TRUE, 2),
('Incendio', 'Creates fire', 'Red', FALSE, 2),
('Homenum Revelio', 'Reveal people nearby', 'Green', FALSE, 5),
('Prior Incantato', 'Reveals last spell cast', 'Red', FALSE, 5),
('Finite Incantatem', 'Negates the effects of many spells.', 'Blue', FALSE, 5),
('Erecto', 'Erects tents or other structures', 'Blue', FALSE, 1),
('Diffindo', 'Cuts or rips material', 'Green', TRUE, 1),
('Stupefy', 'Stuns target', 'Blue', FALSE, 3),
('Repelo Muggletum', 'Repels Muggles', 'Green', TRUE, 2),
('Avada Kedavra', 'The Killing Curse', 'Red', TRUE, 5),
('Aguamenti', 'Shoot water from wand', 'Blue', FALSE, 1),
('Geminio', 'Creates temporary, worthless duplicate of any object', 'Yellow', FALSE, 1),
('Locomotor Mortis', 'Leg-lock curse', 'Green', TRUE, 5),
('Anapneo', 'Clears someone''s airway', 'Blue', FALSE, 4),
('Reducto', 'Explodes object', 'Red', TRUE, 5),
('Obscuro', 'Blindfolds target', 'Red', TRUE, 3),
('Impedimenta', 'Freezes someone advancing toward you', 'Green', TRUE, 5),
('Cave Inimicum/Protego Totalum', 'Strengthens an area''s defenses', 'Red', FALSE, 4),
('Meteolojinx Recanto', 'Ends effects of weather spells', 'Blue', FALSE, 4),
('Specialis Revelio', 'Reveals hidden magical properties in an object', 'Red', FALSE, 2),
('Descendo', 'Moves objects downward', 'Blue', FALSE, 2),
('Defodio', 'Carves through stone and steel', 'Red', FALSE, 4),
('Aparecium', 'Make invisible ink appear', 'Yellow', FALSE, 1),
('Piertotum Locomotor', 'Animates statues', 'Yellow', FALSE, 1),
('Imperio', 'Makes target obey every command', 'Green', TRUE, 5),
('Fidelius Charm', 'Binds a secret to the soul of a Secret-Keeper', 'Blue', TRUE, 5),
('Avis/Oppugno', 'Shoots flock of birds from wand', 'Yellow', FALSE, 1),
('Expulso', 'Explodes objects', 'Red', FALSE, 4),
('Legilimens', 'Reveals memories and thoughts of target', 'Green', TRUE, 5),
('Duro', 'Hardens objects', 'Blue', FALSE, 3),
('Sonorus', 'Amplifies one''s voice', 'Red', TRUE, 2),
('Deprimo', 'Creates great downward pressure', 'Blue', FALSE, 4),
('Levicorpus', 'Levitates target by ankle', 'Green', TRUE, 2),
('Liberacorpus', 'Lowers target of levicorpus', 'Blue', FALSE, 4),
('Mobilicorpus', 'Moves bodies', 'Red', TRUE, 5),
('Confringo', 'Explodes objects into flames', 'Blue', TRUE, 3),
('Densaugeo', 'Makes teeth grow quickly', 'Yellow', FALSE, 1),
('Incarcarous', 'Ties someone up with ropes', 'Green', TRUE, 4),
('Deletrius', 'Dismisses the effects of Prior Incantato', 'Blue', FALSE, 5),
('Rictusempra', 'Tickling Charm', 'Yellow', TRUE, 1),
('Petrificus Totalus', 'Renders target completely immobile', 'Green', TRUE, 5),
('Fiendfyre Curse', 'Makes cursed fire', 'Red', TRUE, 4),
('Tarantallegra', 'Forces target to dance', 'Yellow', FALSE, 1),
('Morsmordre', 'Conjures the Dark Mark', 'Blue', TRUE, 5),
('Sectumsempra', 'Causes severe lacerations', 'Blue', FALSE, 5),
('Crucio', 'Causes immense pain', 'Green', TRUE, 4);


-- =========================
-- create user
-- =========================
CREATE USER IF NOT EXISTS 'spells_user'@'%' IDENTIFIED WITH mysql_native_password BY 'spellspass';
GRANT ALL PRIVILEGES ON *.* TO 'spells_user'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;