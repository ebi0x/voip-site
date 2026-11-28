import { businessContact as c } from "@/lib/business-contact";
export function BusinessContact(){return <address className="min-w-0 break-words not-italic text-sm leading-7 text-[var(--text-muted)]"><a className="inline-flex min-h-11 items-center font-semibold text-[var(--accent-2)] underline" href={c.tel} dir="ltr">{c.phone}</a><p>{c.address}</p></address>}
