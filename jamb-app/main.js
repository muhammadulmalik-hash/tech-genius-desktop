const { app, BrowserWindow, Menu, shell } = require('electron');
const path = require('path');

const SITE_URL = 'https://tech-genius-jamb-practice.vercel.app';
const APP_NAME = 'Tech Genius JAMB Practice';

// Hosts the app is allowed to navigate to inside its own window:
// the JAMB Practice site itself and Paystack (checkout runs there).
const ALLOWED_HOSTS = ['tech-genius-jamb-practice.vercel.app'];

function isAllowedHost(hostname) {
  if (ALLOWED_HOSTS.includes(hostname)) return true;
  // *.paystack.com (checkout pages, e.g. checkout.paystack.com)
  if (hostname === 'paystack.com' || hostname.endsWith('.paystack.com')) return true;
  return false;
}

// Google sign-in must run entirely in the system browser. The OAuth
// state cookie is set by /api/auth/google, and if that route runs in
// the app window the state cookie lands in the app — then Google
// (accounts.google.com) opens in the system browser, the callback
// lands there without the cookie, and the server refuses the sign-in
// ("did not finish safely"). Opening the start route externally keeps
// the whole flow — start, Google, callback — in one browser, where it
// completes. The app itself stays on its sign-in page afterwards.
function isGoogleAuthUrl(url) {
  try {
    return new URL(url).pathname.startsWith('/api/auth/google');
  } catch {
    return false;
  }
}

let mainWindow = null;
let showingOffline = false;

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1280,
    height: 800,
    minWidth: 900,
    minHeight: 600,
    title: APP_NAME,
    icon: path.join(__dirname, 'icon.png'),
    autoHideMenuBar: true,
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true
    }
  });

  // Clean, menu-less window.
  Menu.setApplicationMenu(null);
  mainWindow.setMenuBarVisibility(false);

  mainWindow.loadURL(SITE_URL);

  // Offline / unreachable: show a simple local fallback page with a retry button.
  mainWindow.webContents.on('did-fail-load', (_event, errorCode, _errorDescription, validatedURL) => {
    // Ignore sub-frame failures and the offline page itself.
    if (validatedURL && validatedURL.startsWith('file://')) return;
    if (showingOffline) return;
    showingOffline = true;
    mainWindow.loadFile(path.join(__dirname, 'offline.html'));
  });

  mainWindow.webContents.on('did-navigate', (_event, url) => {
    if (!url.startsWith('file://')) showingOffline = false;
  });

  // Keep allowed navigation inside the app; anything else opens in the browser.
  mainWindow.webContents.on('will-navigate', (event, url) => {
    if (isGoogleAuthUrl(url)) {
      event.preventDefault();
      shell.openExternal(url);
      return;
    }
    let hostname;
    try {
      hostname = new URL(url).hostname;
    } catch {
      event.preventDefault();
      return;
    }
    if (!isAllowedHost(hostname)) {
      event.preventDefault();
      shell.openExternal(url);
    }
  });

  // Popups (e.g. a Paystack window): keep allowed hosts in a new app window,
  // send everything else to the system browser.
  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    if (isGoogleAuthUrl(url)) {
      shell.openExternal(url);
      return { action: 'deny' };
    }
    let hostname;
    try {
      hostname = new URL(url).hostname;
    } catch {
      return { action: 'deny' };
    }
    if (isAllowedHost(hostname)) return { action: 'allow' };
    shell.openExternal(url);
    return { action: 'deny' };
  });

  mainWindow.on('closed', () => {
    mainWindow = null;
  });
}

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
  app.quit();
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});
