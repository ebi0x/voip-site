import {readBoundedJson} from '@/lib/json-security';
import {NextRequest,NextResponse} from 'next/server';
import {db} from '@/lib/db';
import {getSessionCustomerId} from '@/lib/session';
const fields={phone:'phone',email:'email',companyName:'company_name',organizationType:'organization_type',jobTitle:'job_title',industry:'industry',teamSize:'team_size',interest:'interest'} as const;
const reply=(body:object,status=200)=>NextResponse.json(body,{status,headers:{'Cache-Control':'private, no-store'}});
export async function PATCH(request:NextRequest){
 try{
  const id=await getSessionCustomerId();if(!id)return reply({error:'ابتدا وارد حساب شوید.'},401);
  const parsed=await readBoundedJson(request);if(!parsed.ok)return parsed.response;
  const body=parsed.value,values:(string|null)[]=[],sets:string[]=[];
  for(const field of Object.keys(fields) as (keyof typeof fields)[]){
   if(!Object.hasOwn(body,field))continue;
   const raw=body[field];if(typeof raw!=='string')return reply({error:'اطلاعات نامعتبر است.'},400);
   let value=raw.trim();
   if(value.length>120||/[\u0000-\u001f\u007f]/.test(value))return reply({error:'اطلاعات نامعتبر است.'},400);
   if(field==='phone'){
    value=value.replace(/[۰-۹٠-٩]/g,d=>String('۰۱۲۳۴۵۶۷۸۹'.includes(d)?'۰۱۲۳۴۵۶۷۸۹'.indexOf(d):'٠١٢٣٤٥٦٧٨٩'.indexOf(d)));
    if(!/^[+]?\d[\d ()-]{5,19}$/.test(value)||value.replace(/\D/g,'').length<7||value.replace(/\D/g,'').length>15)return reply({error:'شماره تماس معتبر نیست.'},400);
   }
   if(field==='email'&&value&&!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value))return reply({error:'ایمیل معتبر نیست.'},400);
   values.push(value||null);sets.push(`${fields[field]}=$${values.length}`);
  }
  if(!sets.length)return reply({error:'تغییری ارسال نشده است.'},400);
  const r=await db.query(`UPDATE customers SET ${sets.join(',')} WHERE id=$${values.length+1} AND password_hash IS NOT NULL RETURNING id`,[...values,id]);
  if(!r.rowCount)return reply({error:'حساب یافت نشد.'},404);
  return reply({success:true});
 }catch(e){console.error('Profile update failed',e instanceof Error?e.name:'Error');return reply({error:'ذخیره اطلاعات انجام نشد.'},500);}
}
