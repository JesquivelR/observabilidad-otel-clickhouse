import random
import time

from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/pagos")
def listar_pagos():
    time.sleep(random.uniform(0.01, 0.15))
    return jsonify([{"id": i, "monto": round(random.uniform(5, 500), 2)} for i in range(3)])


@app.get("/pagos/error")
def pago_con_error():
    # Ruta que falla a proposito para generar trazas con error.
    raise RuntimeError("fallo simulado al procesar el pago")


@app.get("/salud")
def salud():
    return {"estado": "ok"}
