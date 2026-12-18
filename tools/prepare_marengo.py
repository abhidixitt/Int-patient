from pathlib import Path
import fitz

source=fitz.open('tmp/new-reference/reference.pdf')
assets=Path('assets')
def save_page(index,name,redact=None):
    doc=fitz.open();doc.insert_pdf(source,from_page=index,to_page=index)
    if redact:
        doc[0].add_redact_annot(fitz.Rect(*redact),fill=(1,1,1))
        doc[0].apply_redactions(images=0,graphics=0,text=0)
    doc.set_metadata({});doc.del_xml_metadata()
    doc.save(assets/f'{name}.pdf',garbage=4,deflate=True)
    doc[0].get_pixmap().save(assets/f'{name}.png')
    return doc
save_page(0,'marengo_brochure')
clean=save_page(1,'marengo_estimate_clean',(35,110,558,437.7))
assert 'IQBAL' not in clean[0].get_text()
bank=save_page(2,'marengo_bank_clean',(70,175,300,204))
print('BANK TEXT',bank[0].get_text())

def profile(image,name):
    d=fitz.open();p=d.new_page(width=595.32,height=841.92)
    p.insert_image(p.rect,filename=str(image),keep_proportion=True)
    d.save(assets/f'{name}.pdf',garbage=4,deflate=True)
    p.get_pixmap().save(assets/f'{name}.png')
profile(Path('tmp/new-reference/image10.jpeg'),'marengo_sumant_gupta')
files=sorted(Path(r'C:\Users\admin\Downloads').glob('WhatsApp Image 2026-12-16*.jpeg'))
names=['tarun_sharma','gajinder_goyal','anurag_aggarwal','sameer_kumar','manu_shankar','sushma_sharma','ritesh_mongha']
assert len(files)==len(names)
for f,name in zip(files,names):profile(f,'marengo_'+name)


