import React from 'react';
import { useLocation } from 'react-router-dom';

const quotes = [
  ['Ideas are easy. Implementation is hard.', 'Guy Kawasaki'],
  ['The best way to predict the future is to create it.', 'Peter Drucker'],
  ['Success is not final; failure is not fatal: it is the courage to continue.', 'Winston Churchill'],
  ['A startup is a company designed to grow fast.', 'Paul Graham'],
  ['Move fast and let the results speak.', 'E-Cell DAV Jalandhar'],
];

export default function EntrepreneurshipQuote() {
  const { pathname } = useLocation();
  const quoteIndex = [...pathname].reduce((total, character) => total + character.charCodeAt(0), 0) % quotes.length;

  const [quote, author] = quotes[quoteIndex];

  return (
    <aside
      aria-label="Entrepreneurship quote"
      className="pointer-events-none fixed bottom-3 left-1/2 z-[70] w-[calc(100%-1.5rem)] max-w-3xl -translate-x-1/2 rounded-full border border-[#f1b58b]/30 bg-[#211a16]/92 px-4 py-2.5 text-center shadow-[0_12px_35px_rgba(0,0,0,.28)] backdrop-blur-xl sm:w-auto sm:max-w-[85vw]"
    >
      <p className="truncate text-[9px] font-semibold tracking-wide text-white/90 sm:text-xs">
        “{quote}” <span className="ml-1 text-[#f1b58b]">— {author}</span>
      </p>
    </aside>
  );
}
