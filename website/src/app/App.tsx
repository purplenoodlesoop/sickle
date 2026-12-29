import "@fontsource-variable/gabarito/index.css";
import { LocationProvider } from "preact-iso";
import { BrowserProvider } from "../shell/browser.tsx";
import { Window } from "../shell/Window.tsx";
import "./global.css.ts";

export const App = () => (
  <LocationProvider>
    <BrowserProvider>
      <Window />
    </BrowserProvider>
  </LocationProvider>
);
