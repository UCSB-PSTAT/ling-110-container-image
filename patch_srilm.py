#!/usr/bin/env python3

p_me = 'lm/src/MEModel.cc'
s_me = open(p_me).read()
inst = "\n/* Explicit template instantiations for the estimate() / adapt() overloads\n * called from MEModel.h. Required for newer GCC (14+) on Ubuntu 26.04 (resolute)\n */\ntemplate Boolean MEModel::_estimate<double>(NgramCounts<double> &stats, double alpha, double sigma2);\ntemplate Boolean MEModel::_estimate<unsigned long>(NgramCounts<unsigned long> &stats, double alpha, double sigma2);\ntemplate Boolean MEModel::_adapt<double>(NgramCounts<double> &stats, double alpha, double sigma2);\ntemplate Boolean MEModel::_adapt<unsigned long>(NgramCounts<unsigned long> &stats, double alpha, double sigma2);\n"
open(p_me, 'w').write(s_me + inst)
