CREATE DATABASE IF NOT EXISTS hastane;
USE hastane;

CREATE TABLE poliklinik (
  poliklinik_id INT PRIMARY KEY AUTO_INCREMENT,
  poliklinik_adi VARCHAR(50) NOT NULL
);

CREATE TABLE doktor (
  doktor_id INT PRIMARY KEY AUTO_INCREMENT,
  ad VARCHAR(50) NOT NULL,
  soyad VARCHAR(50) NOT NULL,
  unvan VARCHAR(50),
  uzmanlik VARCHAR(50),
  poliklinik_id INT NOT NULL,
  FOREIGN KEY (poliklinik_id) REFERENCES poliklinik(poliklinik_id)
);

CREATE TABLE servis (
  servis_id INT PRIMARY KEY AUTO_INCREMENT,
  servis_adi VARCHAR(50) NOT NULL,
  poliklinik_id INT NOT NULL,
  FOREIGN KEY (poliklinik_id) REFERENCES poliklinik(poliklinik_id)
);

CREATE TABLE hemsire (
  hemsire_id INT PRIMARY KEY AUTO_INCREMENT,
  ad VARCHAR(50) NOT NULL,
  soyad VARCHAR(50) NOT NULL,
  servis_id INT NOT NULL,
  FOREIGN KEY (servis_id) REFERENCES servis(servis_id)
);

CREATE TABLE hasta (
  hasta_id INT PRIMARY KEY AUTO_INCREMENT,
  tc_no VARCHAR(11) NOT NULL UNIQUE,
  ad VARCHAR(50) NOT NULL,
  soyad VARCHAR(50) NOT NULL,
  dogum_tarihi DATE,
  telefon VARCHAR(15)
);

CREATE TABLE laboratuvar (
  lab_id INT PRIMARY KEY AUTO_INCREMENT,
  lab_adi VARCHAR(50) NOT NULL
);

CREATE TABLE tahlil (
  tahlil_id INT PRIMARY KEY AUTO_INCREMENT,
  tahlil_adi VARCHAR(50) NOT NULL,
  ucret DECIMAL(10,2),
  lab_id INT NOT NULL,
  FOREIGN KEY (lab_id) REFERENCES laboratuvar(lab_id)
);

CREATE TABLE muayene (
  muayene_id INT PRIMARY KEY AUTO_INCREMENT,
  hasta_id INT NOT NULL,
  poliklinik_id INT NOT NULL,
  tarih DATE NOT NULL,
  FOREIGN KEY (hasta_id) REFERENCES hasta(hasta_id),
  FOREIGN KEY (poliklinik_id) REFERENCES poliklinik(poliklinik_id)
);

CREATE TABLE tahlil_istegi (
  istek_id INT PRIMARY KEY AUTO_INCREMENT,
  hasta_id INT NOT NULL,
  tahlil_id INT NOT NULL,
  doktor_id INT NOT NULL,
  tarih DATE NOT NULL,
  FOREIGN KEY (hasta_id) REFERENCES hasta(hasta_id),
  FOREIGN KEY (tahlil_id) REFERENCES tahlil(tahlil_id),
  FOREIGN KEY (doktor_id) REFERENCES doktor(doktor_id)
);
