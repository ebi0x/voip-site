import type {Metadata} from "next";
import Link from "next/link";
import {notFound} from "next/navigation";
import {PublicPage} from "@/components/public-page";
import {services,publicOrigin} from "@/lib/public-site";
type Props={params:Promise<{slug:string}>};
export function generateStaticParams(){return services.map(s=>({slug:s.id}));}
export const dynamicParams=false;
export async function generateMetadata({params}:Props):Promise<Metadata>{const {slug}=await params;const s=services.find(x=>x.id===slug);if(!s)return {};const o=publicOrigin();const title=s.title+" | DAAL OPS";return {title,description:s.description,robots:{index:!!o,follow:!!o},...(o?{alternates:{canonical:o+"/services/"+s.id},openGraph:{title,description:s.description,url:o+"/services/"+s.id,locale:"fa_IR",type:"website"}}:{})};}
export default async function Page({params}:Props){const {slug}=await params;const s=services.find(x=>x.id===slug);if(!s)notFound();const o=publicOrigin();const schema={"@context":"https://schema.org","@type":"Service",name:s.title,description:s.description,provider:{"@type":"Organization",name:"DAAL OPS",...(o?{url:o}:{})}};return <PublicPage title={s.title} description={s.description}>{o&&<script type="application/ld+json" dangerouslySetInnerHTML={{__html:JSON.stringify(schema).replace(/</g,"\\u003c")}}/>}<section className="rounded-2xl border border-[var(--border)] bg-[var(--surface)] p-6"><h2 className="text-xl font-bold">حوزه‌های قابل بررسی</h2><ul className="mt-4 list-disc space-y-3 ps-5 leading-8">{s.items.map(i=><li key={i}>{i}</li>)}</ul><p className="mt-5 text-sm leading-8 text-[var(--text-muted)]">جزئیات فنی، هزینه و زمان اجرا پس از بررسی نیاز شما مشخص می‌شود.</p><Link href="/dashboard/tickets/new?topic=purchase" className="btn-cta mt-5 inline-flex rounded-xl px-5 py-3 font-bold text-white">ثبت درخواست</Link></section></PublicPage>}
