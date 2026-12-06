const AVATAR_PALETTE = [
  { bg: '#FDE6E4', fg: '#B8332B' },
  { bg: '#FFF1D6', fg: '#945700' },
  { bg: '#E3F4EC', fg: '#156E44' },
  { bg: '#E5EEFD', fg: '#2458B8' },
  { bg: '#EEE9FA', fg: '#5335A8' },
  { bg: '#E2F2F4', fg: '#155E6B' },
  { bg: '#FDEDE3', fg: '#A34818' },
  { bg: '#FCE7EA', fg: '#A6233E' },
];

function hashId(id: string): number {
  let h = 0;
  for (let i = 0; i < id.length; i += 1) {
    h = (h * 31 + id.charCodeAt(i)) >>> 0;
  }
  return h % AVATAR_PALETTE.length;
}

export function MemberAvatar({
  id,
  name,
}: {
  id: string;
  name: string;
}) {
  const palette = AVATAR_PALETTE[hashId(id)];
  const trimmed = name.trim();
  const initials = trimmed
    ? trimmed
        .split(/\s+/)
        .slice(0, 2)
        .map((part) => part.charAt(0).toUpperCase())
        .join('')
    : '?';

  return (
    <span
      className="inline-flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-xs font-bold"
      style={{ backgroundColor: palette.bg, color: palette.fg }}
      aria-hidden="true"
    >
      {initials}
    </span>
  );
}
