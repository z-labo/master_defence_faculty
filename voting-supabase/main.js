import {createClient} from '@supabase/supabase-js'
const db=createClient('https://mzumnilxpkdvztmwqrhq.supabase.co','sb_publishable_brm23zr03dJx_CsPPL2p5A_EdtCrmtt',{auth:{persistSession:false,detectSessionInUrl:false}})
const get=async q=>{const {data,error}=await q;if(error)throw error;return data}
const byId=id=>document.getElementById(id)
let uid
window.loginPage=(admin,start)=>{
 const form=byId('login')
 form.onsubmit=async e=>{
  e.preventDefault()
  form.querySelector('button').disabled=true
  try{
   const {user}=await get(db.auth.signInWithPassword({email:form.email.value.trim(),password:form.password.value}))
   uid=user.id
   const me=await get(db.from('r8_members').select('*').eq('id',uid).single())
   if(admin && !(await get(db.from('r8_admins').select('id').eq('id',uid).maybeSingle())))throw Error('管理者権限が必要です。')
   const rows=await get(db.from('r8_program').select('*').order('id'))
   if(rows.length!==38)throw Error('発表者リストを確認してください。')
   const groups={}
   for(const r of rows)(groups[r.day_label]??=[]).push({...r,no:r.id,time:r.start_time.slice(0,5),date:r.day_label})
   await start({dates:Object.keys(groups),items_by_date:groups},me)
   form.reset()
   form.hidden=true
   byId('page').hidden=false
  }catch(err){byId('message').textContent=err.message}
  finally{form.querySelector('button').disabled=false}
 }
 byId('logout').onclick=async()=>{try{await db.auth.signOut({scope:'local'})}finally{location.reload()}}
}
window.myScores=async()=>Object.fromEntries((await get(db.from('r8_scores').select('*').eq('voter',uid))).map(r=>[r.presentation,r.score??'-']))
window.submitScores=async scores=>{
 const rows=Object.entries(scores).map(([presentation,v])=>({presentation:Number(presentation),voter:uid,score:v==='-'?null:v}))
 if(!rows.length)throw Error('採点してください。')
 await get(db.from('r8_scores').upsert(rows,{onConflict:'voter,presentation'}))
}
window.summary=async DATA=>{
 const members=await get(db.from('r8_members').select('*'))
 const names=new Map(members.map(m=>[m.id,m.display_name]))
 const votes=new Map(), list=[]
 const all=[]
 for(let offset=0;;){
  const batch=await get(db.from('r8_scores').select('*').order('voter').order('presentation').range(offset,offset+499))
  if(!batch.length)break
  all.push(...batch)
  offset+=batch.length
 }
 for(const p of Object.values(DATA.items_by_date).flat()){
  const details=[]
  const rows=all.filter(row=>row.presentation===p.no)
  for(const r of rows){
   const evaluatorName=names.get(r.voter)
   if(!evaluatorName)throw Error('評価者名を確認してください。')
   if(!votes.has(r.voter))votes.set(r.voter,{evaluatorName,results:[]})
   votes.get(r.voter).results.push({presenterId:String(p.no),presenter:p.presenter,score:r.score??'-'})
   if(r.score!==null)details.push({evaluatorName,score:r.score})
  }
  const totalScore=details.reduce((s,r)=>s+r.score,0)
  if(details.length)list.push({presenterId:p.no,presenter:p.presenter,details,totalScore,voteCount:details.length,avgScore:totalScore/details.length})
 }
 list.sort((a,b)=>b.avgScore-a.avgScore||b.voteCount-a.voteCount)
 return {all_presenters:list,rawVotes:[...votes.values()],totalEvaluators:votes.size,lastUpdated:new Date().toLocaleString('ja-JP')}
}


