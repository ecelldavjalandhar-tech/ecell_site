import React, { useState, useEffect } from 'react';
import { CalendarDays, MapPin, Users, ArrowRight } from 'lucide-react';
import { Link } from 'react-router-dom';
import { api } from '../services/api';

export default function DavSummit() {
  const [summit, setSummit] = useState(null);
  const [summitImages, setSummitImages] = useState([]);

  useEffect(() => {
    async function loadSummit() {
      const [eventsData, galleryData] = await Promise.all([
        api.getEvents({ status: 'upcoming' }),
        api.getGallery({})
      ]);
      const found = eventsData.find((event) => event.slug === 'e-summit-dav-2025') || eventsData[0];
      setSummit(found);
      setSummitImages(galleryData.slice(0, 6));
    }
    loadSummit();
  }, []);

  if (!summit) {
    return (
      <div className="pt-36 pb-20 text-center">
        <p className="text-sm text-slate-500">Loading summit details...</p>
      </div>
    );
  }

  return (
    <div className="min-h-screen pt-28 pb-24">
      <section className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="relative overflow-hidden rounded-[2rem] bg-slate-950 text-white shadow-2xl">
          <img src={summit.poster_url || ''} alt={summit.title} className="absolute inset-0 h-full w-full object-cover opacity-45" />
          <div className="absolute inset-0 bg-gradient-to-r from-slate-950 via-slate-950/80 to-slate-950/20" />
          <div className="relative max-w-3xl space-y-5 p-7 sm:p-12 lg:p-16">
            <span className="inline-flex rounded-full border border-white/20 bg-white/10 px-4 py-2 text-[10px] font-bold uppercase tracking-[0.2em]">
              DAV College Jalandhar flagship event
            </span>
            <h1 className="text-4xl font-black leading-tight sm:text-6xl">{summit.title}</h1>
            <p className="max-w-2xl text-sm leading-7 text-white/75 sm:text-base">{summit.short_description}</p>
            <div className="flex flex-wrap gap-4 text-xs font-bold text-white/85">
              <span className="flex items-center gap-2"><CalendarDays className="h-4 w-4 text-[#f1b58b]" />{summit.event_date || 'TBD'}</span>
              <span className="flex items-center gap-2"><MapPin className="h-4 w-4 text-[#f1b58b]" />{summit.venue || 'DAV College Jalandhar'}</span>
              <span className="flex items-center gap-2"><Users className="h-4 w-4 text-[#f1b58b]" />500+ participants</span>
            </div>
            <Link to="/gallery" className="inline-flex items-center gap-3 rounded-full bg-[#f1b58b] px-5 py-3 text-xs font-black text-[#211a16]">
              View event gallery <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
        </div>

        <div className="mt-12 grid gap-6 md:grid-cols-3">
          {[
            ['Summit Experience', 'Keynotes, startup booths, investor pitches and founder conversations.'],
            ['Student Impact', 'A platform for young innovators to meet mentors and build their network.'],
            ['Next Edition', 'Watch this space for the upcoming DAV Summit announcements and registrations.'],
          ].map(([title, description]) => (
            <article key={title} className="rounded-3xl border border-slate-200 bg-white p-6 shadow-sm">
              <h2 className="text-lg font-black text-slate-900">{title}</h2>
              <p className="mt-3 text-sm leading-6 text-slate-500">{description}</p>
            </article>
          ))}
        </div>

        {summitImages.length > 0 && (
          <div className="mt-12">
            <h2 className="text-2xl font-black text-slate-900">Summit highlights</h2>
            <div className="mt-5 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
              {summitImages.map((image) => (
                <img key={image.id} src={image.image_url} alt={image.title} className="h-56 w-full rounded-2xl object-cover" loading="lazy" />
              ))}
            </div>
          </div>
        )}
      </section>
    </div>
  );
}
