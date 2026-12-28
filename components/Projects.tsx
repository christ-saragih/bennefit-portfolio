import React from 'react';
import GlassCard from './GlassCard';
import SectionHeader from './SectionHeader';
import ScrollReveal from './ScrollReveal';
import SmartImage from './SmartImage';
import { Loader, ErrorState } from './States';
import { useProjects } from '../hooks/usePortfolio';
import { FolderGit2, ArrowRight, ArrowUpRight } from 'lucide-react';
import { Link } from 'react-router-dom';

const categoryColor = (category?: string) =>
  category === 'Internship' ? 'bg-coral'
    : category === 'Professional' ? 'bg-azure'
      : 'bg-grass';

const Projects: React.FC = () => {
  const { data: projects, isLoading, isError } = useProjects();
  const all = projects ?? [];
  const featured = all.filter((p) => p.isFeatured);
  // Featured projects on the home page; fall back to the first few if none flagged.
  const list = (featured.length ? featured : all).slice(0, 3);

  return (
    <section id="projects" className="px-4 py-20">
      <div className="max-w-6xl mx-auto">
        <ScrollReveal>
          <SectionHeader title="Projects" subtitle="A glimpse into applications I've built." />
        </ScrollReveal>

        {isLoading && <Loader label="Loading projects" />}
        {isError && <ErrorState />}

        <div className="grid grid-cols-1 gap-6 mb-12 md:grid-cols-2 lg:grid-cols-3">
          {list.map((project, index) => (
            <ScrollReveal key={project.id} delay={index * 100} className="h-full">
              <Link to={`/projects/${project.id}`} className="block h-full">
                <GlassCard className="flex flex-col h-full group cursor-pointer !p-0 overflow-hidden">
                  {/* Image */}
                  <div className="relative w-full h-48 overflow-hidden border-b-2 bg-paper dark:bg-night border-ink dark:border-chalk">
                    {project.thumbnail ? (
                      <SmartImage
                        src={project.thumbnail}
                        alt={project.name}
                        wrapperClassName="w-full h-full"
                        className="object-cover w-full h-full"
                      />
                    ) : (
                      <div className="flex items-center justify-center w-full h-full">
                        <FolderGit2 size={40} className="text-ink/40 dark:text-chalk/40" />
                      </div>
                    )}
                    <div className="absolute z-10 p-2 transition-opacity opacity-0 top-3 right-3 neo bg-accent text-ink group-hover:opacity-100">
                      <ArrowUpRight size={16} />
                    </div>
                  </div>

                  <div className="flex flex-col flex-grow p-6">
                    <div className="flex items-center justify-between mb-3">
                      <span className="font-mono text-xs text-ink/60 dark:text-chalk/60">
                        {project.period}
                      </span>
                      {project.category && (
                        <span className={`neo-tag !text-ink ${categoryColor(project.category)}`}>
                          {project.category}
                        </span>
                      )}
                    </div>

                    <h3 className="mb-1 text-xl font-bold">{project.name}</h3>
                    <p className="mb-4 font-mono text-sm text-coral">{project.role}</p>

                    <div className="flex-grow mb-4 space-y-2">
                      {project.description.slice(0, 2).map((desc, i) => (
                        <p key={i} className="flex gap-2 text-sm leading-relaxed text-ink/75 dark:text-chalk/75 line-clamp-2">
                          <span className="font-bold text-coral">›</span>
                          {desc}
                        </p>
                      ))}
                    </div>

                    {project.techStack && (
                      <div className="flex flex-wrap gap-2 pt-4 border-t-2 border-ink dark:border-chalk">
                        {project.techStack.slice(0, 3).map((tech, tIdx) => (
                          <span key={tIdx} className="normal-case neo-tag">
                            {tech}
                          </span>
                        ))}
                        {project.techStack.length > 3 && (
                          <span className="neo-tag">+{project.techStack.length - 3}</span>
                        )}
                      </div>
                    )}
                  </div>
                </GlassCard>
              </Link>
            </ScrollReveal>
          ))}
        </div>

        {list.length > 0 && (
          <ScrollReveal className="flex justify-center" delay={200}>
            <Link to="/projects">
              <button className="px-8 py-3 font-mono text-sm uppercase neo-btn bg-accent text-ink group">
                View All
                <ArrowRight size={18} className="transition-transform group-hover:translate-x-1" />
              </button>
            </Link>
          </ScrollReveal>
        )}
      </div>
    </section>
  );
};

export default Projects;
