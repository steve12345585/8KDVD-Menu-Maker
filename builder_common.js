// Common functions for all builder steps

let projectData = {};
let currentStep = 1;

// Get current step number from filename
function getCurrentStep() {
    const filename = window.location.pathname.split('/').pop();
    const match = filename.match(/Step(\d+)/);
    return match ? parseInt(match[1]) : 1;
}

// Create menu bar HTML
function createMenuBar() {
    currentStep = getCurrentStep();
    const steps = [
        { num: 1, name: 'Certificate', file: 'Step1_Certificate.html' },
        { num: 2, name: 'Video', file: 'Step2_Video.html' },
        { num: 3, name: 'Chapters', file: 'Step3_Chapters.html' },
        { num: 4, name: 'Subtitles', file: 'Step4_Subtitles.html' },
        { num: 5, name: 'License', file: 'Step5_License.html' },
        { num: 6, name: 'Editor', file: 'Step6_Editor.html' },
        { num: 7, name: 'Export', file: 'Step7_Export.html' }
    ];
    
    let menuHTML = '<div class="menu-bar"><ul>';
    menuHTML += '<li><a href="#" onclick="toggleMenu(event, this)">File</a>';
    menuHTML += '<div class="menu-dropdown">';
    menuHTML += '<a href="#" onclick="menuOpenProject()">Open Project...</a>';
    menuHTML += '<a href="#" onclick="menuExportProject()">Export Project...</a>';
    menuHTML += '<a href="#" onclick="menuRenameProject()">Rename Project...</a>';
    menuHTML += '<div class="menu-separator"></div>';
    menuHTML += '<a href="#" onclick="menuSaveProject()">Save Project</a>';
    menuHTML += '<div class="menu-separator"></div>';
    menuHTML += '<a href="index.html">Welcome Screen</a>';
    menuHTML += '</div></li>';
    menuHTML += '<li><a href="#" onclick="toggleMenu(event, this)">Tools</a>';
    menuHTML += '<div class="menu-dropdown">';
    menuHTML += '<a href="https://github.com/steve12345585/Manual-8KDVD-Video-Encoder" target="_blank">8KDVD Video Encoder</a>';
    menuHTML += '</div></li>';
    
    menuHTML += '<li><a href="#" onclick="toggleMenu(event, this)">Steps</a>';
    menuHTML += '<div class="menu-dropdown">';
    steps.forEach(step => {
        if (step.num === currentStep) {
            menuHTML += `<a href="#" class="disabled">Step ${step.num}: ${step.name}</a>`;
        } else {
            menuHTML += `<a href="${step.file}" onclick="saveCurrentStep(); return true;">Step ${step.num}: ${step.name}</a>`;
        }
    });
    menuHTML += '</div></li>';
    menuHTML += '</ul></div>';
    
    return menuHTML;
}

function toggleMenu(event, element) {
    event.preventDefault();
    event.stopPropagation();
    
    // Close all menus
    document.querySelectorAll('.menu-bar > ul > li').forEach(li => {
        li.classList.remove('active');
    });
    
    // Toggle current menu
    const li = element.parentElement;
    if (li.classList.contains('active')) {
        li.classList.remove('active');
    } else {
        li.classList.add('active');
    }
}

// Close menus when clicking outside
document.addEventListener('click', function(e) {
    if (!e.target.closest('.menu-bar')) {
        document.querySelectorAll('.menu-bar > ul > li').forEach(li => {
            li.classList.remove('active');
        });
    }
});

function menuOpenProject() {
    loadProject();
}

function menuExportProject() {
    // Always ask for name when exporting
    if (setProjectName()) {
        saveProject();
    }
}

function menuRenameProject() {
    setProjectName();
}

function menuSaveProject() {
    if (typeof gatherStepData === 'function') {
        const stepData = gatherStepData();
        saveStepData(currentStep, stepData);
    }
    // Ask for project name if it's still TEMP
    const currentName = localStorage.getItem('8KDM_PROJECT_NAME') || 'TEMP';
    if (currentName === 'TEMP') {
        if (setProjectName()) {
            saveProject();
        }
    } else {
        saveProject();
    }
}

function saveCurrentStep() {
    if (typeof gatherStepData === 'function') {
        const stepData = gatherStepData();
        saveStepData(currentStep, stepData);
    }
}

// Load project data from localStorage
function loadProjectData() {
    const saved = localStorage.getItem('8KDM_TEMP');
    if (saved) {
        try {
            projectData = JSON.parse(saved);
            console.log('Loaded project data:', projectData);
            
            // Use a small timeout to ensure all functions are defined
            setTimeout(function() {
                if (typeof loadStepData === 'function') {
                    console.log('Calling loadStepData with:', projectData);
                    loadStepData(projectData);
                } else {
                    console.warn('loadStepData function not found on this page');
                }
            }, 50);
        } catch (e) {
            console.error('Error loading project data:', e);
            alert('Error loading project data: ' + e.message);
        }
    } else {
        console.log('No saved project data found');
    }
}

// Save step data to localStorage
function saveStepData(step, data) {
    projectData = { ...projectData, ...data };
    localStorage.setItem('8KDM_TEMP', JSON.stringify(projectData));
}

// Load project from file
function loadProject() {
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = '.8KDM';
    input.onchange = function(e) {
        const file = e.target.files[0];
        if (file) {
            // Extract project name from filename (without extension)
            const projectName = file.name.replace('.8KDM', '');
            localStorage.setItem('8KDM_PROJECT_NAME', projectName);
            
            const reader = new FileReader();
            reader.onload = function(event) {
                try {
                    const parser = new DOMParser();
                    const xmlDoc = parser.parseFromString(event.target.result, 'text/xml');
                    
                    // Check for parsing errors
                    const parserError = xmlDoc.querySelector('parsererror');
                    if (parserError) {
                        alert('Error parsing XML file: ' + parserError.textContent);
                        return;
                    }
                    
                    projectData = xmlToData(xmlDoc);
                    localStorage.setItem('8KDM_TEMP', JSON.stringify(projectData));
                    
                    // Always navigate to Step 1 to ensure proper loading
                    window.location.href = 'Step1_Certificate.html';
                } catch (error) {
                    console.error('Error loading project:', error);
                    alert('Error loading project: ' + error.message);
                }
            };
            reader.onerror = function() {
                alert('Error reading file');
            };
            reader.readAsText(file);
        }
    };
    input.click();
}

// Get or set project name
function getProjectName() {
    let projectName = localStorage.getItem('8KDM_PROJECT_NAME');
    if (!projectName || projectName === 'TEMP') {
        projectName = prompt('Enter project name:', 'TEMP');
        if (!projectName) {
            projectName = 'TEMP';
        }
        localStorage.setItem('8KDM_PROJECT_NAME', projectName);
    }
    return projectName;
}

function setProjectName() {
    const currentName = localStorage.getItem('8KDM_PROJECT_NAME') || 'TEMP';
    const newName = prompt('Enter project name:', currentName);
    if (newName && newName.trim() !== '') {
        localStorage.setItem('8KDM_PROJECT_NAME', newName.trim());
        return true;
    }
    return false;
}

// Save project to .8KDM file
function saveProject() {
    try {
        // Get project name
        let projectName = getProjectName();
        
        // Gather all data from all steps
        let allData = { ...projectData };
        
        // If we're on a step with gatherStepData, include it
        if (typeof gatherStepData === 'function') {
            const stepData = gatherStepData();
            allData = { ...allData, ...stepData };
        }
        
        // Also save current step before exporting
        if (typeof saveCurrentStep === 'function') {
            saveCurrentStep();
            allData = { ...projectData };
            if (typeof gatherStepData === 'function') {
                const stepData = gatherStepData();
                allData = { ...allData, ...stepData };
            }
        }
        
        const xml = dataToXML(allData);
        const blob = new Blob([xml], { type: 'application/xml' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = projectName + '.8KDM';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        alert('Project exported as ' + projectName + '.8KDM');
    } catch (error) {
        console.error('Export error:', error);
        alert('Error exporting project: ' + error.message);
    }
}

// Convert data to XML
function dataToXML(data) {
    let xml = '<?xml version="1.0" encoding="UTF-8"?>\n';
    xml += '<Project8KDM version="1.0">\n';
    
    // Certificate
    if (data.certificate) {
        const c = data.certificate;
        xml += '  <certificate>\n';
        xml += `    <title>${escapeXML(c.title)}</title>\n`;
        xml += `    <year>${c.year}</year>\n`;
        xml += `    <studio>${escapeXML(c.studio)}</studio>\n`;
        xml += `    <director>${escapeXML(c.director)}</director>\n`;
        if (c.producer) xml += `    <producer>${escapeXML(c.producer)}</producer>\n`;
        if (c.budget) xml += `    <budget>${escapeXML(c.budget)}</budget>\n`;
        if (c.links) {
            xml += '    <links>\n';
            if (c.links.website) xml += `      <link type="website" url="${escapeXML(c.links.website)}" />\n`;
            if (c.links.twitter) xml += `      <link type="twitter" url="${escapeXML(c.links.twitter)}" />\n`;
            if (c.links.facebook) xml += `      <link type="facebook" url="${escapeXML(c.links.facebook)}" />\n`;
            if (c.links.youtube) xml += `      <link type="youtube" url="${escapeXML(c.links.youtube)}" />\n`;
            if (c.links.tmdb) xml += `      <link type="tmdb" url="${escapeXML(c.links.tmdb)}" />\n`;
            if (c.links.snipesearch) xml += `      <link type="snipesearch" url="${escapeXML(c.links.snipesearch)}" />\n`;
            if (c.links.snipesocial) xml += `      <link type="snipesocial" url="${escapeXML(c.links.snipesocial)}" />\n`;
            if (c.links.imdb) xml += `      <link type="imdb" url="${escapeXML(c.links.imdb)}" />\n`;
            xml += '    </links>\n';
        }
        xml += '  </certificate>\n';
    }
    
    // Video
    if (data.video) {
        const v = data.video;
        xml += '  <video>\n';
        xml += `    <payloadName>${escapeXML(v.payloadName)}</payloadName>\n`;
        xml += '    <qualities>\n';
        if (v.qualities) {
            v.qualities.forEach(q => {
                xml += `      <quality>${q}</quality>\n`;
            });
        }
        xml += '    </qualities>\n';
        xml += `    <defaultQuality>${v.defaultQuality}</defaultQuality>\n`;
        if (v.introVideo) xml += `    <introVideo>${escapeXML(v.introVideo)}</introVideo>\n`;
        xml += '  </video>\n';
    }
    
    // Chapters
    if (data.chapters && data.chapters.length > 0) {
        xml += '  <chapters>\n';
        data.chapters.forEach(ch => {
            xml += `    <chapter title="${escapeXML(ch.title)}" time="${ch.time}" />\n`;
        });
        xml += '  </chapters>\n';
    }
    
    // Subtitles
    if (data.subtitles && data.subtitles.length > 0) {
        xml += '  <subtitles>\n';
        data.subtitles.forEach(sub => {
            xml += `    <subtitle code="${escapeXML(sub.code)}" name="${escapeXML(sub.name)}" filename="${escapeXML(sub.filename)}" />\n`;
        });
        xml += '  </subtitles>\n';
    }
    
    // License
    if (data.license) {
        const l = data.license;
        xml += '  <license>\n';
        xml += `    <enabled>${l.enabled}</enabled>\n`;
        xml += `    <region>${l.region}</region>\n`;
        xml += `    <drm>${l.drm}</drm>\n`;
        xml += '  </license>\n';
    }
    
    // Editor
    if (data.editor) {
        xml += '  <editor>\n';
        if (data.editor.menuStructure) {
            const ms = data.editor.menuStructure;
            xml += '    <menuStructure>\n';
            xml += `      <logoText>${escapeXML(ms.logoText || '8KDVD PROJECT')}</logoText>\n`;
            if (ms.backgroundImage) xml += `      <backgroundImage>${escapeXML(ms.backgroundImage)}</backgroundImage>\n`;
            xml += '      <mainButtons>\n';
            ms.mainButtons.forEach(btn => {
                xml += `        <button id="${escapeXML(btn.id)}" text="${escapeXML(btn.text)}" hasSubmenu="${btn.hasSubmenu}" submenuType="${btn.submenuType || ''}" />\n`;
            });
            xml += '      </mainButtons>\n';
            xml += '      <submenus>\n';
            Object.keys(ms.submenus || {}).forEach(btnId => {
                const sub = ms.submenus[btnId];
                xml += `        <submenu buttonId="${escapeXML(btnId)}" type="${escapeXML(sub.type)}">\n`;
                (sub.items || []).forEach(item => {
                    xml += `          <item text="${escapeXML(item.text)}" />\n`;
                });
                xml += '        </submenu>\n';
            });
            xml += '      </submenus>\n';
            xml += '    </menuStructure>\n';
        }
        // Legacy support for old menuItems format
        if (data.editor.menuItems) {
            xml += '    <menuItems>\n';
            data.editor.menuItems.forEach(item => {
                xml += `      <item text="${escapeXML(item.text)}" x="${item.x}" y="${item.y}" width="${item.width || 150}" height="${item.height || 40}" fontSize="${item.fontSize || 16}" color="${item.color || '#333333'}" bgColor="${item.bgColor || '#ffffff'}" borderColor="${item.borderColor || '#ce7210'}" />\n`;
            });
            xml += '    </menuItems>\n';
        }
        xml += '  </editor>\n';
    }
    
    xml += '</Project8KDM>';
    return xml;
}

// Convert XML to data
function xmlToData(xmlDoc) {
    const data = {};
    
    // Check for both old and new root element names (backwards compatibility)
    const rootElement = xmlDoc.querySelector('Project8KDM') || xmlDoc.querySelector('8KDMProject');
    if (!rootElement && xmlDoc.documentElement) {
        // If neither found, use documentElement as fallback
        console.warn('Unknown root element, attempting to parse anyway');
    }
    
    // Certificate
    const cert = xmlDoc.querySelector('certificate');
    if (cert) {
        data.certificate = {
            title: getText(cert, 'title'),
            year: getText(cert, 'year'),
            studio: getText(cert, 'studio'),
            director: getText(cert, 'director'),
            producer: getText(cert, 'producer') || '',
            budget: getText(cert, 'budget') || '',
            links: {}
        };
        const links = cert.querySelectorAll('link');
        links.forEach(link => {
            const type = link.getAttribute('type');
            const url = link.getAttribute('url');
            if (type && url) {
                if (type === 'snipesocial') {
                    data.certificate.links.snipesocial = url;
                } else {
                    data.certificate.links[type] = url;
                }
            }
        });
    }
    
    // Video
    const video = xmlDoc.querySelector('video');
    if (video) {
        data.video = {
            payloadName: getText(video, 'payloadName'),
            qualities: Array.from(video.querySelectorAll('quality')).map(q => q.textContent),
            defaultQuality: getText(video, 'defaultQuality'),
            introVideo: getText(video, 'introVideo') || ''
        };
    }
    
    // Chapters
    const chapters = xmlDoc.querySelectorAll('chapter');
    if (chapters.length > 0) {
        data.chapters = Array.from(chapters).map(ch => ({
            title: ch.getAttribute('title'),
            time: ch.getAttribute('time')
        }));
    }
    
    // Subtitles
    const subtitles = xmlDoc.querySelectorAll('subtitle');
    if (subtitles.length > 0) {
        data.subtitles = Array.from(subtitles).map(sub => ({
            code: sub.getAttribute('code'),
            name: sub.getAttribute('name'),
            filename: sub.getAttribute('filename') || ''
        }));
    }
    
    // License
    const license = xmlDoc.querySelector('license');
    if (license) {
        data.license = {
            enabled: getText(license, 'enabled') === 'true',
            region: getText(license, 'region'),
            drm: getText(license, 'drm')
        };
    }
    
    // Editor
    const editor = xmlDoc.querySelector('editor');
    if (editor) {
        data.editor = {};
        
        // New menuStructure format
        const menuStructure = editor.querySelector('menuStructure');
        if (menuStructure) {
            const ms = {
                logoText: getText(menuStructure, 'logoText') || '8KDVD PROJECT',
                backgroundImage: getText(menuStructure, 'backgroundImage') || '',
                mainButtons: [],
                submenus: {}
            };
            
            const buttons = menuStructure.querySelectorAll('button');
            buttons.forEach(btn => {
                ms.mainButtons.push({
                    id: btn.getAttribute('id'),
                    text: btn.getAttribute('text'),
                    hasSubmenu: btn.getAttribute('hasSubmenu') === 'true',
                    submenuType: btn.getAttribute('submenuType') || ''
                });
            });
            
            const submenus = menuStructure.querySelectorAll('submenu');
            submenus.forEach(sub => {
                const btnId = sub.getAttribute('buttonId');
                const items = Array.from(sub.querySelectorAll('item')).map(item => ({
                    text: item.getAttribute('text')
                }));
                ms.submenus[btnId] = {
                    type: sub.getAttribute('type'),
                    items: items
                };
            });
            
            data.editor.menuStructure = ms;
        }
        
        // Legacy menuItems format
        const items = editor.querySelectorAll('menuItems item');
        if (items.length > 0) {
            data.editor.menuItems = Array.from(items).map(item => ({
                text: item.getAttribute('text'),
                x: parseInt(item.getAttribute('x')),
                y: parseInt(item.getAttribute('y')),
                width: parseInt(item.getAttribute('width')) || 150,
                height: parseInt(item.getAttribute('height')) || 40,
                fontSize: parseInt(item.getAttribute('fontSize')) || 16,
                color: item.getAttribute('color') || '#333333',
                bgColor: item.getAttribute('bgColor') || '#ffffff',
                borderColor: item.getAttribute('borderColor') || '#ce7210'
            }));
        }
    }
    
    return data;
}

function escapeXML(str) {
    if (!str) return '';
    return str.toString()
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
}

function getText(parent, tagName) {
    const el = parent.querySelector(tagName);
    return el ? el.textContent : '';
}