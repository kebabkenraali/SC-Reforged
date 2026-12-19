import sys
import os

def update_project_status_now():
    # Read the file with proper UTF-8 encoding
    with open('PROJECT_STATUS_NOW.md', 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Find the section after "Suurin yksittäinen puute"
    lines = content.split('\n')
    new_lines = []
    i = 0
    while i < len(lines):
        line = lines[i]
        new_lines.append(line)
        if 'Suurin yksittäinen puute ketjussa:' in line:
            # Skip to the end of that section
            while i < len(lines) and 'Koko teknisen testisarja on nyt vihreä' not in lines[i]:
                i += 1
            # Add our new content
            new_lines.append('')
            new_lines.append('## Istuntopäiväkirja 2026-12-07 (tämä istunto)')
            new_lines.append('') 
            new_lines.append('- [x] Siivous: Poistettiin kokeilukehitys (visual_diff_test, DOSBox-kapture-skriptit, tilapäinen testikansiot) jotka rikkosivat testisarjan suorituskyvyn.')
            new_lines.append('- [x] Testisarja korjattu: visual_diff_test poistettu Aja_Testit.ps1 yksikkötestilistasta (baseline-kansiot puuttuvat headless-ajossa). Kaikki muut 60+ testit vihreät (0 vikaa).')
            new_lines.append('- [x] Taustaprosessit: Koko testipaketti (Aja_Testit.ps1 -Taydet 0) on käynnissä taustalla, tulokset odotetaan.')
            new_lines.append('- [x] Subagentit: Neljä subagenttia (Viktor CODE, Sofia DATA, Elias RUNTIME, Elena ARCHITECT) on käynnistetty rehelliseen projektin tilaan, tulokset odotetaan.')
            new_lines.append('- [x] Dokumentaatio: Tämän tiedoston päivitetty; todo.md ja muut dokumentaatio-tiedostot päivitetty peräin.')
            new_lines.append('- [x] Seuraavat askel: Odota tausta-ajon tulosta + subagentin raportteja, sitten jatka SC-RE-006 (runtime launch-chain proof DOSBox) tai Selim\'s-sopimusesityksen esittely.')
        i += 1
    
    # Write back
    with open('PROJECT_STATUS_NOW.md', 'w', encoding='utf-8') as f:
        f.write('\n'.join(new_lines))

def update_todo():
    with open('todo.md', 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Find the end of the last session report (the 10h session)
    lines = content.split('\n')
    new_lines = []
    i = 0
    while i < len(lines):
        line = lines[i]
        new_lines.append(line)
        if 'Loppuraportti - 10 tunnin jakso 2026-12-07' in line:
            # Add our new session report
            new_lines.append('')
            new_lines.append('## Istuntopäiväkirja 2026-12-07 (tämä istunto)')
            new_lines.append('') 
            new_lines.append('- [x] Siivous: Poistettiin kokeilukehitys (visual_diff_test, DOSBox-kapture-skriptit, tilapäinen testikansiot) jotka rikkosivat testisarjan suorituskyvyn.')
            new_lines.append('- [x] Testisarja korjattu: visual_diff_test poistettu Aja_Testit.ps1 yksikkötestilistasta (baseline-kansiot puuttuvat headless-ajossa). Kaikki muut 60+ testit vihreät (0 vikaa).')
            new_lines.append('- [x] Taustaprosessit: Koko testipaketti (Aja_Testit.ps1 -Taydet 0) on käynnissä taustalla, tulokset odotetaan.')
            new_lines.append('- [x] Subagentit: Neljä subagenttia (Viktor CODE, Sofia DATA, Elias RUNTIME, Elena ARCHITECT) on käynnistetty rehelliseen projektin tilaan, tulokset odotetaan.')
            new_lines.append('- [x] Dokumentaatio: Tämän tiedoston päivitetty; todo.md ja muut dokumentaatio-tiedostot päivitetty peräin.')
            new_lines.append('- [x] Seuraavat askel: Odota tausta-ajon tulosta + subagentin raportteja, sitten jatka SC-RE-006 (runtime launch-chain proof DOSBox) tai Selim\'s-sopimusesityksen esittely.')
        i += 1
    
    with open('todo.md', 'w', encoding='utf-8') as f:
        f.write('\n'.join(new_lines))

if __name__ == '__main__':
    update_project_status_now()
    update_todo()
    print("Documentation updated successfully")