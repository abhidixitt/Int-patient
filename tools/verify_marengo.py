"""Inspect emulator-generated fictional PDFs and render every export page."""
from pathlib import Path
import fitz

root=Path('output/marengo');root.mkdir(parents=True,exist_ok=True)
records={
 'sumant-gupta': 'sumant_gupta', 'anurag-aggarwal':'anurag_aggarwal',
 'sushma-sharma':'sushma_sharma', 'ritesh-mongha':'ritesh_mongha',
 'sameer-kumar':'sameer_kumar', 'manu-shankar':'manu_shankar',
 'gajinder-goyal':'gajinder_goyal', 'tarun-sharma':'tarun_sharma',
}
thumbs=fitz.open()
for identifier,asset in records.items():
    path=root/f'qa-{identifier}.pdf';doc=fitz.open(path)
    assert len(doc)==4,(identifier,'page count')
    assert all(abs(p.rect.width-595.32)<.1 and abs(p.rect.height-841.92)<.1 for p in doc)
    text='\n'.join(p.get_text() for p in doc)
    assert 'Aanya Sharma' in text and '6055482037' in text and 'KKBK0000261' in text
    assert 'Wednesday, December 16, 2026' in doc[1].get_text()
    assert 'Wednesday, December 16, 2026' in doc[2].get_text()
    assert all(name.lower() not in (text+str(doc.metadata)).lower() for name in ['IQBAL','NAAMA LAZEM','Asmeret','Tesfaezgi','ERITREA','SLL/CLL'])
    # Outcome is genuinely empty, not the sample's 80% value.
    doctor_bottom=doc[1].search_for('Investigations')[0].y0-2.5
    assert '80%' not in doc[1].get_text()
    assert 'Fictional test entry for layout verification.\nFollow-up after evaluation.' in doc[1].get_text()
    for page_index,base in [(0,'marengo_brochure'),(3,'marengo_'+asset)]:
        source=fitz.open(f'assets/{base}.pdf')
        images=doc[page_index].get_images(full=True);original=source[0].get_images(full=True)
        assert len(images)==len(original)
        for a,b in zip(images,original):
            assert doc.extract_image(a[0])['image']==source.extract_image(b[0])['image'],identifier
    if identifier=='sumant-gupta':
        for i,page in enumerate(doc):page.get_pixmap(matrix=fitz.Matrix(1.5,1.5)).save(root/f'export-page-{i+1}.png')
    p=thumbs.new_page(width=300,height=450)
    p.show_pdf_page(fitz.Rect(0,20,300,445),doc,3)
    p.insert_text((10,14),identifier,fontsize=10)
    print('PASS',identifier,': four A4 pages, correct source images, fictional fields, bank details and clean metadata')
sheet=fitz.open();page=sheet.new_page(width=1200,height=900)
for i in range(8):page.show_pdf_page(fitz.Rect((i%4)*300,(i//4)*450,(i%4+1)*300,(i//4+1)*450),thumbs,i)
page.get_pixmap().save(root/'all-eight-exported-profiles.png')
