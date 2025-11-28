import { useState } from 'react';
import { ProjectCard } from './ProjectCard';

const projects = [
  {
    id: 1,
    title: 'Plateforme E-commerce',
    description: 'Application web complète avec gestion de panier, paiement sécurisé et tableau de bord administrateur.',
    image: 'https://images.unsplash.com/photo-1593720213428-28a5b9e94613?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx3ZWIlMjBkZXZlbG9wbWVudHxlbnwxfHx8fDE3NjQxMjEyOTd8MA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral',
    technologies: ['React', 'Node.js', 'PostgreSQL', 'Stripe'],
    category: 'web',
    demoUrl: '#',
    githubUrl: '#'
  },
  {
    id: 2,
    title: 'Application Mobile Fitness',
    description: 'App de suivi d\'entraînement avec tracking GPS, statistiques personnalisées et défis communautaires.',
    image: 'https://images.unsplash.com/photo-1609921212029-bb5a28e60960?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxtb2JpbGUlMjBhcHAlMjBkZXNpZ258ZW58MXx8fHwxNzY0MDc3MzYyfDA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral',
    technologies: ['React Native', 'Firebase', 'Redux', 'Maps API'],
    category: 'mobile',
    demoUrl: '#',
    githubUrl: '#'
  },
  {
    id: 3,
    title: 'Dashboard Analytics',
    description: 'Tableau de bord interactif avec visualisation de données en temps réel et rapports personnalisables.',
    image: 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxkYXRhJTIwdmlzdWFsaXphdGlvbnxlbnwxfHx8fDE3NjQxMjk4NjF8MA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral',
    technologies: ['TypeScript', 'D3.js', 'Python', 'MongoDB'],
    category: 'data',
    demoUrl: '#',
    githubUrl: '#'
  },
  {
    id: 4,
    title: 'API REST Microservices',
    description: 'Architecture microservices scalable avec authentification JWT et documentation Swagger.',
    image: 'https://images.unsplash.com/photo-1593720213428-28a5b9e94613?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx3ZWIlMjBkZXZlbG9wbWVudHxlbnwxfHx8fDE3NjQxMjEyOTd8MA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral',
    technologies: ['Node.js', 'Express', 'Docker', 'AWS'],
    category: 'backend',
    demoUrl: '#',
    githubUrl: '#'
  },
  {
    id: 5,
    title: 'SaaS de Gestion de Projet',
    description: 'Outil collaboratif avec kanban, timeline, gestion d\'équipe et notifications en temps réel.',
    image: 'https://images.unsplash.com/photo-1593720213428-28a5b9e94613?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx3ZWIlMjBkZXZlbG9wbWVudHxlbnwxfHx8fDE3NjQxMjEyOTd8MA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral',
    technologies: ['Next.js', 'WebSocket', 'PostgreSQL', 'Tailwind'],
    category: 'web',
    demoUrl: '#',
    githubUrl: '#'
  },
  {
    id: 6,
    title: 'Application IoT Smart Home',
    description: 'Interface de contrôle pour objets connectés avec automatisation et monitoring énergétique.',
    image: 'https://images.unsplash.com/photo-1609921212029-bb5a28e60960?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxtb2JpbGUlMjBhcHAlMjBkZXNpZ258ZW58MXx8fHwxNzY0MDc3MzYyfDA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral',
    technologies: ['Flutter', 'MQTT', 'Raspberry Pi', 'Cloud'],
    category: 'mobile',
    demoUrl: '#',
    githubUrl: '#'
  }
];

const filters = [
  { id: 'all', label: 'Tous les projets' },
  { id: 'web', label: 'Web' },
  { id: 'mobile', label: 'Mobile' },
  { id: 'backend', label: 'Backend' },
  { id: 'data', label: 'Data' }
];

interface ProjectsGridProps {
  selectedFilter: string;
  setSelectedFilter: (filter: string) => void;
}

export function ProjectsGrid({ selectedFilter, setSelectedFilter }: ProjectsGridProps) {
  const filteredProjects = selectedFilter === 'all' 
    ? projects 
    : projects.filter(project => project.category === selectedFilter);

  return (
    <section id="projets" className="py-20 px-4 sm:px-6 lg:px-8 bg-white">
      <div className="max-w-7xl mx-auto">
        <div className="text-center mb-12">
          <h2 className="text-slate-900 mb-4">Mes Projets</h2>
          <p className="text-slate-600 max-w-2xl mx-auto mb-8">
            Une sélection de projets récents démontrant mes compétences en développement
          </p>

          {/* Filtres */}
          <div className="flex flex-wrap justify-center gap-3">
            {filters.map(filter => (
              <button
                key={filter.id}
                onClick={() => setSelectedFilter(filter.id)}
                className={`px-6 py-2 rounded-full transition-all ${
                  selectedFilter === filter.id
                    ? 'bg-blue-600 text-white shadow-md'
                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                }`}
              >
                {filter.label}
              </button>
            ))}
          </div>
        </div>

        {/* Grille de projets */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
          {filteredProjects.map(project => (
            <ProjectCard key={project.id} project={project} />
          ))}
        </div>

        {filteredProjects.length === 0 && (
          <div className="text-center py-12">
            <p className="text-slate-500">Aucun projet trouvé pour cette catégorie</p>
          </div>
        )}
      </div>
    </section>
  );
}
