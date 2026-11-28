'use client';
import {useState,type FormEvent} from 'react';
import {useRouter} from 'next/navigation';
import type {Customer} from '@/lib/customer-dashboard/types';
export function ContactEditor({customer}:{customer:Customer}){
 const router=useRouter();const [phone,setPhone]=useState(customer.phone||''),[email,setEmail]=useState(customer.email||''),[saved,setSaved]=useState({phone:customer.phone||'',email:customer.email||''}),[busy,setBusy]=useState(false),[message,setMessage]=useState(''),[error,setError]=useState(false);
 async function submit(e:FormEvent){e.preventDefault();if(busy)return;setBusy(true);setError(false);setMessage('');try{
 const body:Record<string,string>={};if(phone.trim()!==saved.phone)body.phone=phone.trim();if(email.trim()!==saved.email)body.email=email.trim();if(!Object.keys(body).length)return;
 const r=await fetch('/api/auth/profile',{method:'PATCH',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)});const d=await r.json();if(!r.ok||!d.success)throw Error(d.error||'ذخیره انجام نشد.');
 const normalized=phone.trim().replace(/[۰-۹٠-٩]/g,d=>String('۰۱۲۳۴۵۶۷۸۹'.includes(d)?'۰۱۲۳۴۵۶۷۸۹'.indexOf(d):'٠١٢٣٤٥٦٧٨٩'.indexOf(d)));setPhone(normalized);setEmail(email.trim());setSaved({phone:normalized,email:email.trim()});setMessage('اطلاعات تماس ذخیره شد.');router.refresh();
 }catch(e){setError(true);setMessage(e instanceof Error?e.message:'خطای ارتباط');}finally{setBusy(false);}}
 return <form className="cd-panel cd-form" onSubmit={submit}><h2>اطلاعات تماس</h2><p className="cd-account-hint">این اطلاعات برای ارتباط با شماست و هنوز برای بازیابی رمز تأیید نشده است.</p><label>شماره تماس<input type="tel" autoComplete="tel" dir="ltr" maxLength={20} value={phone} disabled={busy} onChange={e=>setPhone(e.target.value)}/></label><label>ایمیل<input type="email" autoComplete="email" dir="ltr" maxLength={120} value={email} disabled={busy} onChange={e=>setEmail(e.target.value)}/></label>{message&&<p role={error?'alert':'status'} className={error?'cd-error':'cd-account-ok'}>{message}</p>}<button className="cd-primary" disabled={busy||(phone.trim()===saved.phone&&email.trim()===saved.email)}>{busy?'در حال ذخیره…':'ذخیره اطلاعات تماس'}</button></form>;
}
