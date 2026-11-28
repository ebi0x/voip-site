import type {Metadata} from "next";
export const metadata:Metadata={robots:{index:false,follow:false}};
import {redirect} from 'next/navigation';
import {findDashboardCustomer} from '@/lib/customer-dashboard/customer';
import {CustomerLogin} from '@/components/customer-dashboard/customer-login';
export default async function Page(){if(await findDashboardCustomer())redirect('/dashboard');return <CustomerLogin/>;}
