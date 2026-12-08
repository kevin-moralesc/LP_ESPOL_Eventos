# Prepara MySQL para el proyecto: crea la base de datos y un usuario propio.
# Se ejecuta UNA sola vez en cada computadora (cada integrante tiene su MySQL local).
# Las tablas no se crean aquí: las crea main.py al iniciar el servidor.
#
# Uso (desde la carpeta backend/):
#   export DB_USER='espol'            # usuario que se va a crear (no puede ser root)
#   export DB_PASSWORD='una_clave'    # clave que tendrá ese usuario
#   python preparar_base.py           # pide la clave de root de MySQL
#
# Después se inicia el servidor con las mismas variables DB_USER y DB_PASSWORD:
#   python -m uvicorn main:app --reload

import getpass
import sys

import mysql.connector

from base_datos import DB_CONFIG, DB_NAME


def main():
    usuario = DB_CONFIG['user']
    clave = DB_CONFIG['password']

    if usuario == 'root' or not clave:
        print("Primero define DB_USER (distinto de root) y DB_PASSWORD, por ejemplo:")
        print("  export DB_USER='espol'")
        print("  export DB_PASSWORD='una_clave'")
        sys.exit(1)

    clave_root = getpass.getpass("Clave del usuario root de MySQL: ")

    try:
        cnx = mysql.connector.connect(
            host=DB_CONFIG['host'],
            port=DB_CONFIG['port'],
            user='root',
            password=clave_root,
        )
    except mysql.connector.Error as error:
        print(f"No se pudo conectar como root: {error}")
        sys.exit(1)

    try:
        cur = cnx.cursor()
        cur.execute(f"CREATE DATABASE IF NOT EXISTS {DB_NAME} CHARACTER SET utf8mb4")
        cur.execute("CREATE USER IF NOT EXISTS %s@'localhost' IDENTIFIED BY %s", (usuario, clave))
        # Si el usuario ya existía, se actualiza su clave para que coincida con DB_PASSWORD.
        cur.execute("ALTER USER %s@'localhost' IDENTIFIED BY %s", (usuario, clave))
        cur.execute(f"GRANT ALL PRIVILEGES ON {DB_NAME}.* TO %s@'localhost'", (usuario,))
        cnx.commit()
    finally:
        cnx.close()

    print(f"Listo: base '{DB_NAME}' y usuario '{usuario}' creados.")
    print("Ahora inicia el servidor: python -m uvicorn main:app --reload")


if __name__ == '__main__':
    main()
