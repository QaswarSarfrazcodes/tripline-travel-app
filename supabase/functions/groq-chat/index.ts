// Keeps the Groq key on the server. Deploy:
//   supabase secrets set GROQ_API_KEY=...
//   supabase functions deploy groq-chat
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const MODELS = ['openai/gpt-oss-120b', 'qwen/qwen3.8-27b'];
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type',
};
const reply = (status: number, error: string) =>
  new Response(JSON.stringify({ error }), { status, headers: { ...cors, 'Content-Type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });

  const supabase = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_ANON_KEY')!);
  const token = (req.headers.get('Authorization') ?? '').replace('Bearer ', '');
  const { data } = await supabase.auth.getUser(token);
  if (!data.user) return reply(401, 'Sign in required');

  const body = await req.json().catch(() => null);
  if (!body || !MODELS.includes(body.model) || !Array.isArray(body.messages)) return reply(400, 'Bad request');

  const upstream = await fetch('https://api.groq.com/openai/v1/chat/completions', {
    method: 'POST',
    headers: { Authorization: `Bearer ${Deno.env.get('GROQ_API_KEY')}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model: body.model,
      messages: body.messages,
      temperature: body.temperature,
      max_tokens: Math.min(Number(body.max_tokens) || 800, 1500),
    }),
  });
  return new Response(upstream.body, { status: upstream.status, headers: { ...cors, 'Content-Type': 'application/json' } });
});
