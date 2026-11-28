import type { Metadata as DaalMetadata } from "next";

const daalTitle =
  "دال آپس | خدمات VoIP، DevOps و زیرساخت شبکه";

const daalDescription =
  "دال آپس؛ خدمات تلفن سازمانی، ویپ، زیرساخت شبکه، دواپس و پشتیبانی فنی.";

function daalPublicOrigin() {
  try {
    const url = new URL(process.env.DAAL_PUBLIC_URL || "");

    if (
      url.protocol !== "https:" ||
      url.username ||
      url.password ||
      url.pathname !== "/" ||
      url.search ||
      url.hash
    ) return undefined;

    return url.origin;
  } catch {
    return undefined;
  }
}

const daalOrigin = daalPublicOrigin();

export const metadata: DaalMetadata = {
  title: { absolute: daalTitle },
  description: daalDescription,

  ...(daalOrigin ? {
    metadataBase: new URL(daalOrigin),
    alternates: { canonical: daalOrigin + "/" }
  } : {}),

  robots: {
    index: Boolean(daalOrigin),
    follow: Boolean(daalOrigin)
  },

  openGraph: {
    type: "website",
    locale: "fa_IR",
    siteName: "DAAL OPS",
    title: daalTitle,
    description: daalDescription,
    ...(daalOrigin ? { url: daalOrigin + "/" } : {})
  },

  twitter: {
    card: "summary",
    title: daalTitle,
    description: daalDescription
  }
};

import { CustomerAuthRedirect as DaalLandingAuthRedirect } from "@/components/customer-dashboard/auth-redirect";
import { Faq } from "@/components/faq";
import { Footer } from "@/components/footer";
import { Header } from "@/components/header";
import { Hero } from "@/components/hero";
import { Packages } from "@/components/packages";
import { PanelProvider } from "@/components/panels/panel-provider";
import { Process } from "@/components/process";
import { ScrollRail } from "@/components/scroll-rail";
import { Services } from "@/components/services";
import { Showcase } from "@/components/showcase";
import { Support } from "@/components/support";
import { MobileBottomNav } from "@/components/mobile-bottom-nav";

function Home() {
  return (
    <PanelProvider>
      <ScrollRail />

      <Header /><DaalLandingAuthRedirect />

      <main id="main-content" className="min-w-0 flex-1">
        <Hero />
        <Services />
        <Showcase />
        <Packages />
        <Process />
        <Support />
        <Faq />
      </main>

      <Footer />

      {/* Space for the mobile navigation */}
      <div
        aria-hidden="true"
        className="h-[calc(76px+env(safe-area-inset-bottom))] md:hidden"
      />

      <MobileBottomNav />
    </PanelProvider>
  );
}
// DAAL-V62-PUBLIC-LANDING
export default async function DaalCustomerLandingPage() {

  return <><Home /></>;
}
