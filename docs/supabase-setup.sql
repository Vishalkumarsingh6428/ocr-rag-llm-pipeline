-- =====================================================
-- Supabase database setup for OCR + RAG + LLM project
-- Run this once in the Supabase SQL Editor
-- =====================================================

-- 1. Enable the pgvector extension for vector similarity search
create extension if not exists vector;

-- 2. Table to store text chunks and their embeddings
-- Note: Gemini's gemini-embedding-001 model is configured here
-- to output 768-dimensional vectors (via outputDimensionality param)
create table documents (
  id bigserial primary key,
  content text,
  source_file text,
  embedding vector(768),
  created_at timestamp default now()
);

-- 3. Function to perform semantic similarity search
-- Returns the top N most similar chunks to a given query embedding
create or replace function match_documents (
  query_embedding vector(768),
  match_count int default 5
)
returns table (
  id bigint,
  content text,
  source_file text,
  similarity float
)
language sql stable
as $$
  select
    documents.id,
    documents.content,
    documents.source_file,
    1 - (documents.embedding <=> query_embedding) as similarity
  from documents
  order by documents.embedding <=> query_embedding
  limit match_count;
$$;
