## Implémentation d'un VectorStore sur PostgreSQL avec l'extension `pgvector`
## Nécessite d'avoir installé pgvector sur PostgreSQL et le package nim `db_connector`
import std/[json, strutils, sequtils]
import ../utils/async_compat
import db_connector/db_postgres
import ./vector

type
  PostgresVectorStore* = ref object of VectorStore
    db*: DbConn
    tableName*: string

proc newPostgresVectorStore*(connectionString: string, tableName: string = "agent_documents"): PostgresVectorStore =
  ## Initialise le Vector Store Postgres. 
  ## Format de connectionString : "host=localhost port=5432 user=myuser password=mypass dbname=mydb"
  ##
  ## ATTENTION : Nécessite l'extension pgvector !
  let db = open("", "", "", connectionString)
  
  # Active l'extension pgvector si elle n'y est pas
  db.exec(sql"CREATE EXTENSION IF NOT EXISTS vector;")
  
  # Crée la table si elle n'existe pas
  # On utilise le type `vector` (sans dimension explicite pour s'adapter à n'importe quel provider)
  db.exec(sql(
    "CREATE TABLE IF NOT EXISTS " & tableName & " (" &
    "id VARCHAR(255) PRIMARY KEY, " &
    "content TEXT NOT NULL, " &
    "metadata TEXT, " &
    "embedding vector" & 
    ");"
  ))
  
  PostgresVectorStore(db: db, tableName: tableName)

method addDocument*(store: PostgresVectorStore, doc: Document) =
  ## Ajoute ou met à jour un document dans PostgreSQL
  # Convertit seq[float] vers le format texte '[0.1, 0.2, ...]' attendu par pgvector
  let vecStr = "[" & doc.embedding.mapIt($it).join(",") & "]"
  
  let query = sql(
    "INSERT INTO " & store.tableName & " (id, content, metadata, embedding) " &
    "VALUES (?, ?, ?, ?::vector) " &
    "ON CONFLICT (id) DO UPDATE SET " &
    "content = EXCLUDED.content, metadata = EXCLUDED.metadata, embedding = EXCLUDED.embedding"
  )
  store.db.exec(query, doc.id, doc.content, doc.metadata, vecStr)

method search*(store: PostgresVectorStore, queryEmbedding: seq[float], topK: int = 3): Future[seq[Document]] {.async.} =
  ## Recherche de similarité (Cosine Distance avec l'opérateur `<=>`)
  let vecStr = "[" & queryEmbedding.mapIt($it).join(",") & "]"
  
  let query = sql(
    "SELECT id, content, metadata " &
    "FROM " & store.tableName & " " &
    "ORDER BY embedding <=> ?::vector LIMIT ?"
  )
  
  let rows = store.db.getAllRows(query, vecStr, $topK)
  
  var results: seq[Document] = @[]
  for row in rows:
    results.add(Document(
      id: row[0],
      content: row[1],
      metadata: row[2],
      embedding: @[] # On ne charge pas le vecteur en RAM pour économiser la mémoire
    ))
  return results

proc close*(store: PostgresVectorStore) =
  ## Ferme la connexion à la base de données
  store.db.close()
