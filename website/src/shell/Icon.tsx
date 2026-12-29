import type { JSX } from "preact";

const shapes = {
  arcs: (
    <g stroke-width="1.5">
      <path d="M2.2 11.5a5.8 5.8 0 0 1 11.6 0" />
      <path d="M4.6 11.5a3.4 3.4 0 0 1 6.8 0" />
      <path d="M7 11.5a1 1 0 0 1 2 0" />
    </g>
  ),
  feather: <path d="M3 13 9.5 6.5M4.6 11.4V8.2L9 3.6a2.7 2.7 0 0 1 3.8 3.8l-4.6 4.4H4.6" />,
  shield: <path d="M8 2.2 12.8 4v3.8c0 3-2 5-4.8 6-2.8-1-4.8-3-4.8-6V4L8 2.2Z" />,
  ring: (
    <g>
      <circle cx="8" cy="8" r="2" />
      <path d="M12.6 5A5.6 5.6 0 0 0 3.4 5M3.4 11a5.6 5.6 0 0 0 9.2 0" />
    </g>
  ),
  down: <path d="M8 2.5v7.3M4.8 7 8 10.2 11.2 7M3 13.3h10" />,
  code: <path d="M5.4 4.4 1.900 8l3.500 3.600M10.600 4.400 14.100 8l-3.500 3.600" />,
  page: <path d="M4 2.5h5.2L12 5.3v8.2H4v-11ZM6.2 8h3.6M6.2 10.6h3.6" />,
  folder: <path d="M2.3 4.2h4l1.3 1.6h6.1v6.7H2.3V4.2Z" />,
  chevron: <path d="m6 4 4 4-4 4" />,
  back: <path d="M13 8H3.4M7.4 4 3.4 8l4 4" />,
  forward: <path d="M3 8h9.6M8.6 4l4 4-4 4" />,
  reload: <path d="M12.8 8.4A4.9 4.9 0 1 1 11.4 4.6M11.8 2.2v2.7H9.1" />,
  close: <path d="m4.5 4.5 7 7m0-7-7 7" />,
  box: <path d="M2.6 3.2h10.8v2.9H2.6V3.2ZM3.7 6.2v6.6h8.6V6.2M6.5 8.7h3" />,
  split: <path d="M2.4 3.2h11.2v9.6H2.4V3.2ZM8 3.2v9.6" />,
  search: <path d="M7 11.6a4.6 4.6 0 1 0 0-9.2 4.6 4.6 0 0 0 0 9.2ZM10.4 10.4l3.2 3.2" />,
  pin: <path d="M6 2.6h4M6.6 2.6v4L4.4 9h7.2L9.4 6.6v-4M8 9v4.6" />,
  moon: <path d="M12.9 9.6A5.4 5.4 0 0 1 6.4 3.1a5.4 5.4 0 1 0 6.5 6.5Z" />,
  leaf: <path d="M3 13c.6-6 3.6-9.6 10-10-.2 6.4-3.4 9.4-8.4 8.7M3 13c1.4-3 3.4-5 6-6.2" />,
  tools: <path d="M2.6 5.6h10.8v7H2.6v-7ZM5.9 5.600V3.400h4.200v2.200M2.6 8.700h10.8" />,
} as const satisfies { readonly [name: string]: JSX.Element };

export type IconName = keyof typeof shapes;

export const Icon = ({ name, size = 16 }: { readonly name: IconName; readonly size?: number }) => (
  <svg
    aria-hidden="true"
    fill="none"
    height={size}
    stroke="currentColor"
    stroke-linecap="round"
    stroke-linejoin="round"
    stroke-width="1.4"
    viewBox="0 0 16 16"
    width={size}
  >
    {shapes[name]}
  </svg>
);

const glyphs = [
  <circle cx="8" cy="8" r="3.4" />,
  <path d="M4.5 4.500h7v7h-7z" />,
  <path d="M8 4 12.3 11.700H3.700z" />,
  <path d="M4 6.200h8v1.600H4zM4 9.200h5.500v1.600H4z" />,
] as const;

/** The icon of an invented site: its colour, and one of four shapes, both by its address. */
export const SiteIcon = ({
  id,
  hue,
  size = 16,
}: {
  readonly id: string;
  readonly hue: number;
  readonly size?: number;
}) => (
  <svg aria-hidden="true" height={size} viewBox="0 0 16 16" width={size}>
    <rect fill={`oklch(0.62 0.16 ${hue})`} height="16" rx="4.5" width="16" />
    <g fill="oklch(1 0 0 / 0.92)">
      {glyphs[((id.codePointAt(0) ?? 0) + id.length) % glyphs.length]}
    </g>
  </svg>
);
