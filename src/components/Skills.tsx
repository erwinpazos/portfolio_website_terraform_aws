import { Code, Database, Layout, Smartphone, Cloud, GitBranch } from 'lucide-react';

const skills = [
  {
    icon: Code,
    title: 'Frontend',
    technologies: ['React', 'TypeScript', 'Tailwind CSS', 'Next.js'],
    color: 'blue'
  },
  {
    icon: Database,
    title: 'Backend',
    technologies: ['Node.js', 'Python', 'PostgreSQL', 'MongoDB'],
    color: 'green'
  },
  {
    icon: Smartphone,
    title: 'Mobile',
    technologies: ['React Native', 'Flutter', 'iOS', 'Android'],
    color: 'purple'
  },
  {
    icon: Cloud,
    title: 'Cloud & DevOps',
    technologies: ['AWS', 'Docker', 'Kubernetes', 'CI/CD'],
    color: 'orange'
  },
  {
    icon: Layout,
    title: 'UI/UX Design',
    technologies: ['Figma', 'Adobe XD', 'Prototyping', 'Wireframing'],
    color: 'pink'
  },
  {
    icon: GitBranch,
    title: 'Outils',
    technologies: ['Git', 'GitHub', 'Jira', 'Agile/Scrum'],
    color: 'indigo'
  }
];

const colorClasses = {
  blue: 'bg-blue-100 text-blue-600',
  green: 'bg-green-100 text-green-600',
  purple: 'bg-purple-100 text-purple-600',
  orange: 'bg-orange-100 text-orange-600',
  pink: 'bg-pink-100 text-pink-600',
  indigo: 'bg-indigo-100 text-indigo-600'
};

export function Skills() {
  return (
    <section id="competences" className="py-20 px-4 sm:px-6 lg:px-8">
      <div className="max-w-7xl mx-auto">
        <div className="text-center mb-12">
          <h2 className="text-slate-900 mb-4">Compétences Techniques</h2>
          <p className="text-slate-600 max-w-2xl mx-auto">
            Un large éventail de technologies et d'outils pour concrétiser vos projets
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {skills.map((skill, index) => {
            const Icon = skill.icon;
            return (
              <div 
                key={index}
                className="bg-white rounded-xl p-6 shadow-sm hover:shadow-md transition-shadow border border-slate-200"
              >
                <div className={`inline-flex p-3 rounded-lg ${colorClasses[skill.color as keyof typeof colorClasses]} mb-4`}>
                  <Icon className="w-6 h-6" />
                </div>
                <h3 className="text-slate-900 mb-3">{skill.title}</h3>
                <div className="flex flex-wrap gap-2">
                  {skill.technologies.map((tech, techIndex) => (
                    <span 
                      key={techIndex}
                      className="px-3 py-1 bg-slate-100 text-slate-700 rounded-full text-sm"
                    >
                      {tech}
                    </span>
                  ))}
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
