# Conexión a MySQL y creación de las tablas (base común del grupo).
# Proyecto de Lenguajes de Programación 2026-II - ESPOL
#
# Configuración por variables de entorno (cada integrante tiene su MySQL local):
#   DB_HOST (localhost), DB_PORT (3306), DB_USER (root), DB_PASSWORD (vacía),
#   DB_NAME (espol_eventos)

import os
from contextlib import contextmanager

import mysql.connector

DB_NAME = os.getenv('DB_NAME', 'espol_eventos')
DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'port': int(os.getenv('DB_PORT', '3306')),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD', ''),
}

# Tablas compartidas. Ya están creadas para todos: no las modifiques.
#   eventos:         las usa Kenny; cupos_disponibles empieza igual a cupo_maximo
#   inscripciones:   las usa Kevin
#   calificaciones:  las usa Miguel
TABLAS = [
    """
    CREATE TABLE IF NOT EXISTS eventos (
        id INT AUTO_INCREMENT PRIMARY KEY,
        titulo VARCHAR(150) NOT NULL,
        descripcion TEXT NOT NULL,
        categoria VARCHAR(50) NOT NULL,
        fecha DATE NOT NULL,
        hora TIME NOT NULL,
        lugar VARCHAR(150) NOT NULL,
        cupo_maximo INT NOT NULL,
        cupos_disponibles INT NOT NULL
    )
    """,
    """
    CREATE TABLE IF NOT EXISTS inscripciones (
        id INT AUTO_INCREMENT PRIMARY KEY,
        evento_id INT NOT NULL,
        nombre VARCHAR(120) NOT NULL,
        correo VARCHAR(120) NOT NULL,
        fecha_inscripcion DATETIME DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY uq_inscripcion (evento_id, correo),
        FOREIGN KEY (evento_id) REFERENCES eventos(id)
    )
    """,
    """
    CREATE TABLE IF NOT EXISTS calificaciones (
        id INT AUTO_INCREMENT PRIMARY KEY,
        evento_id INT NOT NULL,
        correo VARCHAR(120) NOT NULL,
        puntuacion TINYINT NOT NULL,
        comentario TEXT NULL,
        UNIQUE KEY uq_calificacion (evento_id, correo),
        FOREIGN KEY (evento_id) REFERENCES eventos(id)
    )
    """,
]


@contextmanager
def conexion():
    """Abre una conexión a MySQL y la cierra al terminar.

    Uso:
        with conexion() as cnx:
            cur = cnx.cursor(dictionary=True)
            cur.execute("SELECT ...", (valor,))
            cnx.commit()   # solo si escribes
    """
    cnx = mysql.connector.connect(database=DB_NAME, **DB_CONFIG)
    try:
        yield cnx
    finally:
        cnx.close()


def inicializar_base():
    """Crea la base de datos y las tablas si todavía no existen."""
    cnx = mysql.connector.connect(**DB_CONFIG)
    try:
        cur = cnx.cursor()
        cur.execute(f"CREATE DATABASE IF NOT EXISTS {DB_NAME} CHARACTER SET utf8mb4")
        cur.execute(f"USE {DB_NAME}")
        for sentencia in TABLAS:
            cur.execute(sentencia)
        cnx.commit()
    finally:
        cnx.close()
