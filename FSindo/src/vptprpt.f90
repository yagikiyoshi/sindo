!---+----1----+----2----+----3----+----4----+----5----+----6----+----7----+----80
!   Last modified  2013/05/01
!   Copyright 2013
!   Kiyoshi Yagi
!---+----1----+----2----+----3----+----4----+----5----+----6----+----7----+----80
!
   Subroutine Vptprpt_infrared()

   USE Prpt_mod
   USE Grid_surface_mod, only : nData
   USE Constants_mod
   USE IR_mod

   Implicit None

   Integer :: ifl
   Character(11) :: IRdataFile
   Character(15) :: IRspectrumFile
   Character(30) :: vmpWfn,matrixDataFile

   Integer :: Nstate,Target_getNstate
   Integer :: maxCup,Target_getMaxCup,cp,ci,cj
   Integer, allocatable :: mi(:),vi(:)
   Real(8), allocatable :: Evmp(:)
   Character(120) :: line

   Integer :: iCnf(Nfree),zCnf(Nfree)
   Real(8) :: mat(nData)

   Real(8) :: PI,mufi,dE

   Integer :: i,j,k,l,m
   Real(8) :: E0,E1

      PI = Acos(-1.0D+00)

      ! The IR calc. is designed for zero-point and virtual VSCF
      vmpWfn='vmp-w.wfn'
      Call Target_read(vmpWfn)
      Nstate=Target_getNstate()
      maxCup=Target_getMaxCup()
      Allocate(mi(maxCup),vi(maxCup))

      Allocate(Evmp(0:Nstate))
      
      Call file_indicator(30,ifl)
      Open(ifl,file=vmpWfn,status='old',form='FORMATTED')
      line=''
      Do while(index(line,'OPTIONS: maxSum, maxEx, nCUP')==0)
         Read(ifl,'(a)') line
      End do
      Read(ifl,*)
      Do i=0,Nstate
         Read(ifl,*)
         Read(ifl,*)
         Read(ifl,*)
         Read(ifl,*) E0,E1,Evmp(i)
      End do
      Close(ifl)

      zCnf=0

      Call file_indicator(30,ifl)
      IRdataFile = 'vmp-IR.data'
      Open(ifl,file=IRdataFile,status='unknown',form='FORMATTED')
      write(ifl,'(''     Omega (cm-1)     IR (km mol-1)      Config.'')')

      iCnf=0
      Do i=1,Nstate

         dE = (Evmp(i)-Evmp(0))*H2wvn
         if(dE < minOmega) cycle
         if(maxOmega > 0.0D+00 .and. dE > maxOmega) cycle

         Call Target_getConf(i,ci,mi,vi)
         Do m=1,ci
            iCnf(mi(m))=vi(m)
         End do

         Call Pmat_getMatrix(ci,mi,iCnf,zCnf,mat)
         mufi=0.D+00
         Do k=1,nData
            mufi=mufi + mat(k)*mat(k)
         End do
         mufi=2.0D+00/3.D+00*PI*dE/H2wvn/vlight/vlight*B2A*1d-13*avogadro*mufi

         write(ifl,'(f15.4,e20.6,5x,10(i3,''_'',i1,2x))') &
                 dE,mufi,(mi(m),vi(m),m=1,ci)

         Do m=1,ci
            iCnf(mi(m))=0
         End do

      End do

      Close(ifl)

      IRspectrumFile = 'vmp-IR.spectrum'
      Call IR_genSpectrum(IRdataFile,IRspectrumFile)

      Call Target_destruct()

      Deallocate(Evmp,mi,vi)

      write(iout,100) 
  100 Format(6x,'-> DONE FOR VMP SPECTRUM : [ vmp-IR.data / vmp-IR.spectrum ]',/)

   End subroutine

!---+----1----+----2----+----3----+----4----+----5----+----6----+----7----+----80
!
   Subroutine Vptprpt_raman()

   USE Prpt_mod
   USE Grid_surface_mod, only : nData
   USE Constants_mod
   USE IR_mod

   Implicit None

   Integer :: ifl,jfl
   Character(14) :: IRdataFile
   Character(18) :: IRspectrumFile
   Character(16) :: IRmatrixFile
   Character(30) :: vmpWfn,matrixDataFile

   Integer :: Nstate,Target_getNstate
   Integer :: maxCup,Target_getMaxCup,cp,ci,cj
   Integer, allocatable :: mi(:),vi(:)
   Real(8), allocatable :: Evmp(:)
   Character(120) :: line

   Integer :: iCnf(Nfree),zCnf(Nfree)
   Real(8) :: mat(nData)

   Real(8) :: PI,mufi,dE,a2(2)

   Integer :: i,j,k,l,m
   Real(8) :: E0,E1

      PI = Acos(-1.0D+00)

      ! The IR calc. is designed for zero-point and virtual VSCF
      vmpWfn='vmp-w.wfn'
      Call Target_read(vmpWfn)
      Nstate=Target_getNstate()
      maxCup=Target_getMaxCup()
      Allocate(mi(maxCup),vi(maxCup))

      Allocate(Evmp(0:Nstate))
      
      Call file_indicator(30,ifl)
      Open(ifl,file=vmpWfn,status='old',form='FORMATTED')
      line=''
      Do while(index(line,'OPTIONS: maxSum, maxEx, nCUP')==0)
         Read(ifl,'(a)') line
      End do
      Read(ifl,*)
      Do i=0,Nstate
         Read(ifl,*)
         Read(ifl,*)
         Read(ifl,*)
         Read(ifl,*) E0,E1,Evmp(i)
      End do
      Close(ifl)

      zCnf=0

      Call file_indicator(30,ifl)
      IRdataFile = 'vmp-raman.data'
      Open(ifl,file=IRdataFile,status='unknown',form='FORMATTED')
      write(ifl,'(''     Omega (cm-1)   45a2+7g2 (Angs**6)   Config.'')')

      Call file_indicator(30,jfl)
      IRmatrixFile = 'vmp-raman.matrix'
      Open(jfl,file=IRmatrixFile,status='unknown',form='FORMATTED')
      write(jfl,'(5x,''Omega (cm-1)'',5x,''a2 (Angs**6)'',8x,''g2 (Angs**6)'',8x,&
                ''XX (Angs**6)'',8x,''YX (Angs**6)'',8x,''YY (Angs**6)'',8x,&
                ''ZX (Angs**6)'',8x,''ZY (Angs**6)'',8x,''ZZ (Angs**6)'')')

      iCnf=0
      Do i=1,Nstate

         dE = (Evmp(i)-Evmp(0))*H2wvn
         if(dE < minOmega) cycle
         if(maxOmega > 0.0D+00 .and. dE > maxOmega) cycle

         Call Target_getConf(i,ci,mi,vi)
         Do m=1,ci
            iCnf(mi(m))=vi(m)
         End do

         Call Pmat_getMatrix(ci,mi,iCnf,zCnf,mat)

         a2=0.D+00

         a2(1)=(mat(1)+mat(3)+mat(6))/3
         a2(1)=a2(1)*a2(1)

         a2(2)=a2(2)+(mat(1)-mat(3))*(mat(1)-mat(3))
         a2(2)=a2(2)+(mat(1)-mat(6))*(mat(1)-mat(6))
         a2(2)=a2(2)+(mat(3)-mat(6))*(mat(3)-mat(6))
         a2(2)=a2(2)+6*(mat(2)*mat(2)+mat(4)*mat(4)+mat(5)*mat(5))
         a2(2)=a2(2)/2

         a2=a2*B2A*B2A*B2A*B2A*B2A*B2A

         mufi=45*a2(1)+7*a2(2)

         write(ifl,'(f15.4,e20.6,5x,10(i3,''_'',i1,2x))') &
                 dE,mufi,(mi(m),vi(m),m=1,ci)

         write(jfl,'(f15.4,8(e20.6))') dE,a2,mat

         Do m=1,ci
            iCnf(mi(m))=0
         End do

      End do

      Close(ifl)
      Close(jfl)

      IRspectrumFile = 'vmp-raman.spectrum'
      Call IR_genSpectrum(IRdataFile,IRspectrumFile)

      Call Target_destruct()

      Deallocate(Evmp,mi,vi)

      write(iout,100) 
  100 Format(6x,'-> DONE FOR VMP SPECTRUM : [ vmp-raman.data / vmp-raman.matrix / vmp-raman.spectrum ]',/)

   End subroutine

!---+----1----+----2----+----3----+----4----+----5----+----6----+----7----+----80
