import { ArrowDown } from 'lucide-react';
import { ImageWithFallback } from './figma/ImageWithFallback';

export function Hero() {
  return (
    <section className="relative min-h-[600px] flex items-center justify-center px-4 sm:px-6 lg:px-8 py-20">
      <div className="absolute inset-0 overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-br from-blue-600/10 to-purple-600/10" />
        <ImageWithFallback 
          src="https://images.unsplash.com/photo-1683813479742-4730f91fa3ec?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjb2RpbmclMjB3b3Jrc3BhY2UlMjBsYXB0b3B8ZW58MXx8fHwxNzY0MDk5ODgxfDA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral"
          alt="Workspace"
          className="w-full h-full object-cover opacity-20"
        />
      </div>
      
      <div className="relative max-w-4xl mx-auto text-center">
        <div className="inline-block mb-4 px-4 py-2 bg-blue-100 text-blue-700 rounded-full">
          Développeur Full Stack
        </div>
        
        <h1 className="text-slate-900 mb-6">
          Créateur de Solutions Digitales
        </h1>
        
        <p className="text-slate-600 max-w-2xl mx-auto mb-8">
          Passionné par le développement web et mobile, je transforme vos idées en applications 
          performantes et intuitives. Découvrez mes projets et compétences techniques.
        </p>
        
        <div className="flex flex-col sm:flex-row gap-4 justify-center">
          <a 
            href="#projets"
            className="px-8 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors"
          >
            Voir mes projets
          </a>
          <a 
            href="#contact"
            className="px-8 py-3 bg-white text-blue-600 border-2 border-blue-600 rounded-lg hover:bg-blue-50 transition-colors"
          >
            Me contacter
          </a>
        </div>

        <div className="mt-12 animate-bounce">
          <ArrowDown className="w-6 h-6 text-slate-400 mx-auto" />
        </div>
      </div>
    </section>
  );
}
