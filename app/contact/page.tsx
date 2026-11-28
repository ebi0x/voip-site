import type { Metadata } from "next";
import { PublicPage } from "@/components/public-page";
import { BusinessContact } from "@/components/business-contact";
import { publicOrigin } from "@/lib/public-site";
export function generateMetadata(): Metadata { const o=publicOrigin(); return {title:"تماس با دال آپس",description:"شماره تماس و نشانی DAAL OPS",robots:{index:!!o,follow:!!o},...(o?{alternates:{canonical:o+"/contact"}}:{})}; }
export default function Page(){return <PublicPage title="تماس با ما" description="برای هماهنگی و پیگیری خدمات با دال آپس در ارتباط باشید."><BusinessContact/><a href="/dashboard/tickets/new" className="mt-5 inline-flex min-h-11 items-center underline">ثبت تیکت پشتیبانی</a></PublicPage>}
