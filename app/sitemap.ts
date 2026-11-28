import type {MetadataRoute} from "next";
import {publicOrigin,publicPaths} from "@/lib/public-site";
export const dynamic="force-dynamic";
export default function sitemap():MetadataRoute.Sitemap{const o=publicOrigin();return o?publicPaths.map(p=>({url:o+p})):[];}
