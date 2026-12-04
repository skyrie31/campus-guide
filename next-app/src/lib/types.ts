export type Content = {
  id: string;
  kind: "location" | "procedure" | "faq" | "information";
  title: string;
  category: string;
  body: string;
  location_id?: string | null;
  details: {
    building?: string;
    room?: string;
    officeHours?: string;
    contact?: string;
    mapPosition?: string;
    office?: string;
    requirements?: string[];
    steps?: string[];
    keywords?: string[];
  };
};
export type Note = {
  id: string;
  content_id: string;
  body: string;
  updated_at: string;
};
