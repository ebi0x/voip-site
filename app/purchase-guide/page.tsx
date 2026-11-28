import type {Metadata} from "next";
import {PublicPage} from "@/components/public-page";
export const metadata:Metadata={title:"راهنمای خرید خدمات",robots:{index:false,follow:false}};
export default function Page(){return <PublicPage title="راهنمای خرید خدمات" description="مسیر ثبت درخواست، پرداخت و تحویل خدمت"><ol className="list-decimal space-y-4 ps-6 leading-9"><li>در پنل مشتری درخواست خرید را ثبت کنید.</li><li>شرایط و مبلغ خدمت را در مکالمه با پشتیبانی بررسی کنید.</li><li>پس از صدور درخواست پرداخت، مطابق اطلاعات همان درخواست اقدام کنید.</li><li>رسید را ارسال کنید؛ ثبت رسید به معنی تأیید پرداخت نیست.</li><li>وضعیت راه‌اندازی و تحویل را در پنل پیگیری کنید.</li></ol><p className="mt-6 leading-8">شرایط قراردادی، لغو و بازپرداخت باید پیش از پرداخت مشخص و تأیید شوند.</p></PublicPage>}
