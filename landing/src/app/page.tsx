import { Navbar } from "@/components/sections/Navbar";
import { Hero } from "@/components/sections/Hero";
import { TrustBar } from "@/components/sections/TrustBar";
import { HowItWorks } from "@/components/sections/HowItWorks";
import { FindCare } from "@/components/sections/FindCare";
import { TalkToDoctor } from "@/components/sections/TalkToDoctor";
import { Categories } from "@/components/sections/Categories";
import { ForDoctors } from "@/components/sections/ForDoctors";
import { ForFacilities } from "@/components/sections/ForFacilities";
import { Safety } from "@/components/sections/Safety";
import { Testimonials } from "@/components/sections/Testimonials";
import { Pricing } from "@/components/sections/Pricing";
import { Faq } from "@/components/sections/Faq";
import { FinalCta } from "@/components/sections/FinalCta";
import { Footer } from "@/components/sections/Footer";

export default function Home() {
  return (
    <>
      <Navbar />
      <main id="main">
        <Hero />
        <TrustBar />
        <HowItWorks />
        <FindCare />
        <TalkToDoctor />
        <Categories />
        <ForDoctors />
        <ForFacilities />
        <Safety />
        <Testimonials />
        <Pricing />
        <Faq />
        <FinalCta />
      </main>
      <Footer />
    </>
  );
}
