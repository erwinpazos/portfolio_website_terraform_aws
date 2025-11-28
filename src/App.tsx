import { useState } from 'react';
import { Header } from './components/Header';
import { Hero } from './components/Hero';
import { ProjectsGrid } from './components/ProjectsGrid';
import { Skills } from './components/Skills';
import { Footer } from './components/Footer';

export default function App() {
  const [selectedFilter, setSelectedFilter] = useState<string>('all');

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-slate-100">
      <Header />
      <Hero />
      <Skills />
      <ProjectsGrid selectedFilter={selectedFilter} setSelectedFilter={setSelectedFilter} />
      <Footer />
    </div>
  );
}
