import type {Metadata} from 'next';
import type {ReactNode} from 'react';
import {redirect} from 'next/navigation';
export const metadata:Metadata={robots:{index:false,follow:false}};
export default function Layout({children}:{children:ReactNode}){
 if(process.env.NODE_ENV==='production')redirect('/#support');
 return children;
}
