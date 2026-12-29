import { useQuery, type UseQueryOptions } from "@tanstack/react-query";
import * as api from "../lib/queries";

// Only report an error when there is nothing to show: if a background refresh
// fails (e.g. Supabase is down), the prerendered content stays on screen.
function useContent<T>(options: UseQueryOptions<T>) {
  const { data, isLoading, isLoadingError } = useQuery(options);
  return { data, isLoading, isError: isLoadingError };
}

export const useProfile = () =>
  useContent({ queryKey: ["profile"], queryFn: api.getProfile });

export const useSocialLinks = () =>
  useContent({ queryKey: ["social_links"], queryFn: api.getSocialLinks });

export const useExperiences = () =>
  useContent({ queryKey: ["experiences"], queryFn: api.getExperiences });

export const useEducation = () =>
  useContent({ queryKey: ["education"], queryFn: api.getEducation });

export const useCertifications = () =>
  useContent({ queryKey: ["certifications"], queryFn: api.getCertifications });

export const useSkills = () =>
  useContent({ queryKey: ["skills"], queryFn: api.getSkills });

export const useProjects = () =>
  useContent({ queryKey: ["projects"], queryFn: api.getProjects });

export const useProject = (slug: string) =>
  useContent({
    queryKey: ["project", slug],
    queryFn: () => api.getProjectBySlug(slug),
    enabled: !!slug,
  });
