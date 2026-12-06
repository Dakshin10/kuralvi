import { RoadmapBanner } from '../components/RoadmapBanner';

export function RoadmapPage({
  title,
  description,
}: {
  title: string;
  description: string;
}) {
  return <RoadmapBanner title={title} description={description} />;
}
