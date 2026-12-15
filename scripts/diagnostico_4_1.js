print("=== LABORATORIO 4.1: DIAGNOSTICO INICIAL ===");
print("Fecha del diagnostico:");
print(new Date());

print("\n=== TOTAL DE DOCUMENTOS ===");
print(db.Ventas.countDocuments());

print("\n=== CONSULTA POR CLIENTE ===");
printjson(
  db.Ventas.find({idcliente: 101})
    .explain("executionStats")
);

print("\n=== ESTADISTICAS DE LA COLECCION ===");
printjson(db.Ventas.stats());
