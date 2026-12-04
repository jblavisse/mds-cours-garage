# Garage des Trois Ponts · le projet des démos

Le garage tel qu'il était à la fin de la séance du 20/11 : la base Supabase (clients, véhicules, rendez-vous d'atelier, documents du RAG), n8n, l'agent de l'atelier et le RAG.

Le garage et le café utilisent les mêmes ports Supabase : **une seule base à la fois**. Arrêtez celle du café (`npx supabase stop` dans son dossier) avant de lancer celle-ci.

## Ce qu'il vous faut

- **Docker Desktop**, lancé.
- **Node.js** (pour `npx supabase`).
- **Ollama**, puis les deux modèles du cours :

```bash
ollama pull qwen3:4b-instruct   # le modèle de l'agent et du RAG
ollama pull nomic-embed-text    # les embeddings du RAG
```

## 1. Lancer n8n

```bash
docker compose up -d
```

n8n du garage : http://localhost:5679 (créez votre compte au premier lancement). Il tourne à côté de celui du café, qui reste sur le port 5678.

## 2. Lancer la base du garage

```bash
npm install
npx supabase start
npx supabase db reset
```

`db reset` crée les tables `customers`, `vehicles`, `appointments` et `garage_documents` : 2 clients (Camille Martin, Karim Benali), 3 véhicules (Clio 3, 208, Kangoo) et 4 rendez-vous.

- Studio (pour voir les tables) : http://localhost:54323
- La clé dont n8n a besoin : `npx supabase status`, ligne **service_role key** (ou **Secret key**).

## 3. Les credentials dans n8n

Créez-les avec ces noms : vous les reconnaîtrez dans les nœuds.

| Nom du credential | Type | Réglage |
|---|---|---|
| `Ollama local` | Ollama | URL `http://host.docker.internal:11434` |
| `Supabase (clé secrète)` | Header Auth | nom `apikey`, valeur = la clé service_role |
| `Supabase (service_role)` | Supabase API | Host `http://host.docker.internal:54321`, Service Role Secret = la clé service_role |

Depuis n8n (dans Docker), votre Mac s'appelle `host.docker.internal`, jamais `localhost`.

## 4. Importer les workflows

Dans n8n : **Create workflow → ⋯ → Import from file**, un fichier à la fois.

| Fichier | Ce qu'il fait | Pour vérifier |
|---|---|---|
| `workflows/01-agent-atelier.json` | l'agent de l'atelier : client → véhicules → rendez-vous | dans le chat, « Quels sont les prochains rendez-vous du Kangoo de Karim Benali ? » → vidange le 24/11, pneus hiver le 15/12 |
| `workflows/02-rag-indexer.json` | range un document dans `garage_documents` | voir l'étape 5 |
| `workflows/03-rag-repondre.json` | répond avec les documents du garage | **Execute workflow** après l'étape 5 |

Posez une question à la fois : avec plusieurs questions d'un coup, l'agent peut mélanger les réponses.

**Après chaque import, vérifiez les credentials** : ouvrez chaque nœud qui en utilise un (Ollama, Supabase, Mailpit) et choisissez celui du tableau ci-dessus. n8n ne relie pas les credentials par leur nom : s'il en existe plusieurs du même type, il peut prendre le mauvais (par exemple une clé publique à la place de la clé secrète, et Supabase répond « permission denied »).

## 5. Donner le document au RAG

1. Publiez `Garage · J3 · 2 · RAG : indexer une fiche` (bouton **Publish**).
2. Ouvrez http://localhost:5679/form/garage-rag-ajout et envoyez `documents/infos-pratiques.md`.
3. Dans Studio, la table `garage_documents` contient 3 lignes.
4. Lancez `Garage · J3 · 3 · RAG : répondre avec les fiches` : « Combien coûte une vidange ? » → 89 €, pièces et main-d'œuvre comprises.

## Tout arrêter

```bash
docker compose down
npx supabase stop
```
