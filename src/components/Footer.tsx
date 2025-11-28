import { Code2, Mail, MapPin, Phone } from 'lucide-react';

export function Footer() {
  return (
    <footer id="contact" className="bg-slate-900 text-white py-16 px-4 sm:px-6 lg:px-8">
      <div className="max-w-7xl mx-auto">
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8 mb-12">
          {/* À propos */}
          <div>
            <div className="flex items-center gap-2 mb-4">
              <Code2 className="w-6 h-6 text-blue-400" />
              <span>Portfolio</span>
            </div>
            <p className="text-slate-400">
              Développeur passionné, créant des solutions digitales innovantes et performantes.
            </p>
          </div>

          {/* Navigation */}
          <div>
            <h3 className="mb-4">Navigation</h3>
            <ul className="space-y-2">
              <li>
                <a href="#projets" className="text-slate-400 hover:text-white transition-colors">
                  Projets
                </a>
              </li>
              <li>
                <a href="#competences" className="text-slate-400 hover:text-white transition-colors">
                  Compétences
                </a>
              </li>
              <li>
                <a href="#contact" className="text-slate-400 hover:text-white transition-colors">
                  Contact
                </a>
              </li>
            </ul>
          </div>

          {/* Technologies */}
          <div>
            <h3 className="mb-4">Technologies</h3>
            <ul className="space-y-2 text-slate-400">
              <li>React & Next.js</li>
              <li>TypeScript</li>
              <li>Node.js</li>
              <li>Cloud & DevOps</li>
            </ul>
          </div>

          {/* Contact */}
          <div>
            <h3 className="mb-4">Contact</h3>
            <ul className="space-y-3">
              <li className="flex items-center gap-2 text-slate-400">
                <Mail className="w-4 h-4" />
                <a href="mailto:contact@example.com" className="hover:text-white transition-colors">
                  contact@example.com
                </a>
              </li>
              <li className="flex items-center gap-2 text-slate-400">
                <Phone className="w-4 h-4" />
                <span>+33 6 12 34 56 78</span>
              </li>
              <li className="flex items-center gap-2 text-slate-400">
                <MapPin className="w-4 h-4" />
                <span>Paris, France</span>
              </li>
            </ul>
          </div>
        </div>

        <div className="pt-8 border-t border-slate-800 text-center text-slate-400">
          <p>© 2025 Portfolio. Tous droits réservés.</p>
        </div>
      </div>
    </footer>
  );
}
