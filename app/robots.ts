import type {MetadataRoute} from "next";
import {publicOrigin,publicPaths} from "@/lib/public-site";
export const dynamic="force-dynamic";
export default function robots():MetadataRoute.Robots{const o=publicOrigin();return o?{rules:{userAgent:"*",allow:[...publicPaths.map(p=>p+"$"),"/_next/","/images/","/fonts/","/videos/","/favicon.ico","/robots.txt","/sitemap.xml"],disallow:"/"},sitemap:o+"/sitemap.xml"}:{rules:{userAgent:"*",disallow:"/"}};}
