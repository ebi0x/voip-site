import Link from 'next/link';
import '@/components/payments.css';
import {redirect} from 'next/navigation';
import {db} from '@/lib/db';
import {getSessionCustomerId} from '@/lib/session';
import {Heading,Empty} from '@/components/customer-dashboard/ui';
import {date,fa} from '@/lib/customer-dashboard/types';

const paymentLabels:Record<string,string>={awaiting_payment:'در انتظار پرداخت',review:'در انتظار بررسی',verifying:'در حال تطبیق',rejected:'رسید رد شده',approved:'پرداخت تأیید شده'};
const serviceLabels:Record<string,string>={pending:'در انتظار راه‌اندازی',provisioning:'در حال راه‌اندازی',delivered:'تحویل داده شده'};
const size=20;
export default async function Page({searchParams}:{searchParams:Promise<{page?:string|string[]}>}){
 const id=await getSessionCustomerId();if(!id)redirect('/login');
 const raw=(await searchParams).page;
 const page=typeof raw==='string'&&/^[1-9]\d{0,3}$/.test(raw)?Number(raw):1;
 let rows;
 try{
  rows=(await db.query(`SELECT id,ticket_id,title,amount::text,created_at,service_status,
   CASE WHEN status='review' AND verification_started_at IS NOT NULL THEN 'verifying' ELSE status END AS status
   FROM daal_payment_requests WHERE customer_id=$1
   ORDER BY created_at DESC,id DESC LIMIT $2 OFFSET $3`,[id,size+1,(page-1)*size])).rows;
 }catch{
  return <><Heading eyebrow="سوابق خرید" title="خریدهای من" description="درخواست‌های پرداخت ثبت‌شده برای حساب شما."/><section className="cd-panel"><p role="alert" className="cd-error">دریافت سوابق انجام نشد.</p><Link className="cd-secondary" href="/dashboard/orders">تلاش مجدد</Link></section></>;
 }
 const more=rows.length>size;
 return <><Heading eyebrow="سوابق خرید" title="خریدهای من" description="درخواست‌های پرداخت و وضعیت تحویل خدمات؛ این بخش فاکتور رسمی نیست." action={<Link className="cd-secondary" href="/dashboard/billing">پرداخت‌ها و رسیدها</Link>}/><section className="cd-panel">
 {!rows.length?<Empty title="سابقه‌ای در این صفحه وجود ندارد" description="برای خرید یا مشاوره می‌توانید درخواست جدید ثبت کنید." action={<Link className="cd-primary" href="/dashboard/services">مشاهده خدمات</Link>}/>:<div className="dp-service-grid">{rows.slice(0,size).map(r=><article className="dp-service-card" key={r.id}><span className="dp-status" data-status={r.status}>{paymentLabels[r.status]||'وضعیت نامشخص'}</span><h3>{r.title}</h3><p>{Number(r.amount).toLocaleString('fa-IR')} تومان</p><p>ثبت: {date(r.created_at)}</p>{r.status==='approved'&&<p>{serviceLabels[r.service_status]||'وضعیت تحویل نامشخص'}</p>}<div className="dp-actions"><Link className="dp-btn primary" href={`/dashboard/billing?payment=${r.id}`}>جزئیات پرداخت</Link>{r.ticket_id&&<Link className="dp-btn" href={`/dashboard/tickets/${r.ticket_id}`}>مکالمه خرید</Link>}</div></article>)}</div>}
 <div className="cd-pagination">{page>1&&<Link className="cd-secondary" href={`/dashboard/orders?page=${page-1}`}>قبلی</Link>}<b>صفحه {fa(page)}</b>{more&&page<9999&&<Link className="cd-secondary" href={`/dashboard/orders?page=${page+1}`}>بعدی</Link>}</div></section></>;
}
