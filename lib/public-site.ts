import { services } from "@/lib/site-data";
export { services };
export function publicOrigin(){
 try { const u=new URL(process.env.DAAL_PUBLIC_URL||"");
 if(u.protocol!=="https:"||u.username||u.password||u.pathname!=="/"||u.search||u.hash)return undefined;
 return u.origin; } catch {return undefined;}
}
export const publicPaths=["/","/services",...services.map(s=>`/services/${s.id}`),"/about","/contact"];
