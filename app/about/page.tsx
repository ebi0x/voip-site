import type {Metadata} from "next";
import {PublicPage} from "@/components/public-page";
import {publicOrigin} from "@/lib/public-site";
export function generateMetadata():Metadata{const o=publicOrigin();return {title:"درباره دال آپس",description:"آشنایی با حوزه فعالیت DAAL OPS",robots:{index:!!o,follow:!!o},...(o?{alternates:{canonical:o+"/about"}}:{})};}
export default function Page(){return <PublicPage title="درباره دال آپس" description="DAAL OPS در حوزه راهکارهای تلفنی، شبکه، سرور، DevOps و اتوماسیون فعالیت می‌کند."><p className="leading-9">مسیر همکاری از بررسی نیاز، تعیین دامنه کار و اعلام شرایط شروع می‌شود. برای پیگیری درخواست‌ها و هماهنگی اجرا می‌توانید از پنل مشتریان استفاده کنید.</p></PublicPage>}
