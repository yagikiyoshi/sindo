package makePES;

import molecule.ElectronicData;

/**
 * Generate a file containing the Polarizability data.
 * @author Shohei Osaki
 * @version 1.0
 * @since Sindo 4.1.1 (?)
 */
public class GenAlphafile extends GenGridfile {

   public GenAlphafile(String title, GridFileName gfilename){
      nData = 6;
      ext = ".alpha";
      label = new String[6];
      label[0] = "XX";
      label[1] = "YX";
      label[2] = "YY";
      label[3] = "ZX";
      label[4] = "ZY";
      label[5] = "ZZ";
      this.title = title;
      this.setGridFileName(gfilename);
      this.setOrigin();
   }

   protected double[] getProperty(ElectronicData edata) {
      double[] alpha = edata.getPolarizability();
      return alpha;
   }

}
