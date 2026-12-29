import React, { useEffect } from 'react';
import GlassCard from '../components/GlassCard';
import SmartImage from '../components/SmartImage';
import { Loader, ErrorState } from '../components/States';
import { useProjects } from '../hooks/usePortfolio';
import { FolderGit2, ArrowUpRight, ArrowLeft } from 'lucide-react';
import { Link } from 'react-router-dom';
import { useSeo } from '../hooks/useSeo';
import { PROJECTS_META } from '../lib/seo';

const categoryColor = (category?: string) =>
  category === 'Internship' ? 'bg-coral'
    : category === 'Professional' ? 'bg-azure'
      : 'bg-grass';

const AllProjects: React.FC = () => {
  const { data: projects, isLoading, isError } = useProjects();
  useSeo(PROJECTS_META);

  useEffect(() => {
    window.scrollTo(0, 0);
  }, []);

  return (
    <section className="min-h-screen px-4 pt-32 pb-20">
      <div className="max-w-6xl mx-auto">

        <div className="mb-12">
          <Link to="/" className="inline-flex items-center gap-2 mb-6 font-mono text-sm font-bold uppercase group">
            <ArrowLeft size={16} className="transition-transform group-hover:-translate-x-1" />
            Back to Home
          </Link>
          <h1 className="text-4xl font-bold tracking-tight uppercase md:text-6xl">
            All Projects
          </h1>
          <div className="w-24 h-2 mt-4 border-2 bg-accent border-ink dark:border-chalk"></div>
          <p className="max-w-2xl mt-5 text-lg text-ink/70 dark:text-chalk/70">
            Web apps, internal platforms, and data systems I've built at work, during internships, and on my own.
          </p>
        </div>

        {isLoading && <Loader label="Loading projects" />}
        {isError && <ErrorState />}
        {!isLoading && !isError && projects?.length === 0 && (
          <p className="font-mono text-ink/60 dark:text-chalk/60">No projects yet.</p>
        )}

        <div className="grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-3">
          {(projects ?? []).map((project) => (
            <Link to={`/projects/${project.id}`} key={project.id} className="block h-full">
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

                  <div className="flex-grow mb-6 space-y-2">
                    {project.description.slice(0, 3).map((desc, i) => (
                      <p key={i} className="flex gap-2 text-sm leading-relaxed text-ink/75 dark:text-chalk/75 line-clamp-2">
                        <span className="font-bold text-coral">›</span>
                        {desc}
                      </p>
                    ))}
                  </div>

                  {project.techStack && (
                    <div className="flex flex-wrap gap-2 pt-4 mt-auto border-t-2 border-ink dark:border-chalk">
                      {project.techStack.slice(0, 4).map((tech, tIdx) => (
                        <span key={tIdx} className="normal-case neo-tag">
                          {tech}
                        </span>
                      ))}
                      {project.techStack.length > 4 && (
                        <span className="neo-tag">+{project.techStack.length - 4}</span>
                      )}
                    </div>
                  )}
                </div>
              </GlassCard>
            </Link>
          ))}
        </div>
      </div>
    </section>
  );
};

export default AllProjects;
