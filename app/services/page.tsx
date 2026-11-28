import type {Metadata} from "next";
import Link from "next/link";
import {PublicPage} from "@/components/public-page";
import {services,publicOrigin} from "@/lib/public-site";
const title="خدمات VoIP، شبکه و DevOps | DAAL OPS";
export function generateMetadata():Metadata{const o=publicOrigin();return {title,description:"آشنایی با راهکارهای تلفن سازمانی، شبکه، سرور و خودکارسازی دال آپس.",robots:{index:!!o,follow:!!o},...(o?{alternates:{canonical:o+"/services"}}:{})};}
export default function Page(){return <PublicPage title="خدمات دال آپس" description="راهکار مناسب را بر اساس نیاز کسب‌وکار خود بررسی کنید."><div className="grid gap-4 sm:grid-cols-2">{services.map(s=><Link key={s.id} href={`/services/${s.id}`} className="min-w-0 rounded-2xl border border-[var(--border)] bg-[var(--surface)] p-6"><h2 className="text-xl font-bold">{s.title}</h2><p className="mt-3 leading-8 text-[var(--text-muted)]">{s.description}</p><span className="mt-4 inline-block text-[var(--accent-2)]">جزئیات خدمت ←</span></Link>)}</div></PublicPage>}
