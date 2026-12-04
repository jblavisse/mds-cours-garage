-- Jour 3 · démo RAG : les morceaux des documents du garage et leurs vecteurs.
create extension if not exists vector with schema extensions;

create table public.garage_documents (
  id        bigint generated always as identity primary key,
  content   text not null,                          -- le morceau de texte
  metadata  jsonb not null default '{}'::jsonb,     -- ex. {"source": "fiche-atelier-fictive.md"}
  embedding extensions.vector(768) not null         -- nomic-embed-text produit 768 nombres
);

-- Seul n8n (clé service_role) lit et écrit cette table.
alter table public.garage_documents enable row level security;
revoke all on public.garage_documents from anon, authenticated;
grant all on public.garage_documents to service_role;

create index on public.garage_documents using hnsw (embedding extensions.vector_cosine_ops);

-- La fonction que n8n appelle pour retrouver les morceaux les plus proches d'une question.
create or replace function public.match_garage_documents(
  query_embedding extensions.vector(768),
  match_count integer default 4,
  filter jsonb default '{}'::jsonb
)
returns table (id bigint, content text, metadata jsonb, similarity double precision)
language sql stable
as $$
  select d.id, d.content, d.metadata, 1 - (d.embedding <=> query_embedding) as similarity
  from public.garage_documents as d
  where d.metadata @> coalesce(filter, '{}'::jsonb)
  order by d.embedding <=> query_embedding
  limit match_count;
$$;

revoke all on function public.match_garage_documents(extensions.vector, integer, jsonb) from public;
grant execute on function public.match_garage_documents(extensions.vector, integer, jsonb) to service_role;
